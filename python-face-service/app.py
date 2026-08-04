import os
import urllib.request
import cv2
import numpy as np
from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.responses import JSONResponse
from PIL import Image
import io

app = FastAPI(title="ANDX Face Service", version="1.0.0")

# Paths and URLs
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODELS_DIR = os.path.join(BASE_DIR, "models")
os.makedirs(MODELS_DIR, exist_ok=True)

YUNET_MODEL_PATH = os.path.join(MODELS_DIR, "face_detection_yunet_2023mar.onnx")
# Use GitHub Git LFS media URL for direct binary download
YUNET_URL = "https://media.githubusercontent.com/media/opencv/opencv_zoo/main/models/face_detection_yunet/face_detection_yunet_2023mar.onnx"

SFACE_MODEL_PATH = os.path.join(MODELS_DIR, "face_recognition_sface_2021dec.onnx")
# Use GitHub Git LFS media URL for direct binary download
SFACE_URL = "https://media.githubusercontent.com/media/opencv/opencv_zoo/main/models/face_recognition_sface/face_recognition_sface_2021dec.onnx"

# Global model sessions
detector = None
recognizer = None

def download_file(url, dest_path):
    # Self-healing: if file exists but is under 10KB, it's probably a Git LFS pointer text, so delete it
    if os.path.exists(dest_path) and os.path.getsize(dest_path) < 10240:
        print(f"[PythonFace] Deleting invalid/pointer file at {dest_path}")
        os.remove(dest_path)
        
    if os.path.exists(dest_path):
        return

    print(f"[PythonFace] Downloading {url} to {dest_path}...")
    try:
        req = urllib.request.Request(
            url, 
            headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'}
        )
        with urllib.request.urlopen(req) as response, open(dest_path, 'wb') as out_file:
            meta = response.info()
            file_size = int(meta.get("Content-Length", 0))
            print(f"[PythonFace] File size: {file_size / (1024*1024):.2f} MB")
            
            block_sz = 65536
            downloaded = 0
            while True:
                buffer = response.read(block_sz)
                if not buffer:
                    break
                downloaded += len(buffer)
                out_file.write(buffer)
                # print progress every 5MB
                if downloaded % (5 * 1024 * 1024) < block_sz:
                    print(f"[PythonFace] Downloaded {downloaded / (1024*1024):.2f} MB / {file_size / (1024*1024):.2f} MB")
                
        print("[PythonFace] Download complete.")
    except Exception as e:
        print(f"[PythonFace] Error downloading {url}: {e}")
        if os.path.exists(dest_path):
            os.remove(dest_path)
        raise RuntimeError(f"Failed to download model from {url}. Error: {e}")

def init_models():
    global detector, recognizer
    
    # 1. Download models
    download_file(YUNET_URL, YUNET_MODEL_PATH)
    download_file(SFACE_URL, SFACE_MODEL_PATH)

    # 2. Initialize YuNet Face Detector
    print("[PythonFace] Initializing YuNet face detector...")
    detector = cv2.FaceDetectorYN.create(
        model=YUNET_MODEL_PATH,
        config="",
        input_size=(320, 320),
        score_threshold=0.6,
        nms_threshold=0.3,
        top_k=5000
    )

    # 3. Initialize SFace Face Recognizer
    print("[PythonFace] Initializing SFace face recognizer...")
    recognizer = cv2.FaceRecognizerSF.create(
        model=SFACE_MODEL_PATH,
        config=""
    )
    print("[PythonFace] Models initialized successfully.")

# Use modern startup handler
@app.on_event("startup")
async def startup_event():
    init_models()

def is_frontal_full_face(face):
    """
    Memeriksa apakah wajah yang terdeteksi YuNet adalah wajah depan penuh (full face).
    Menolak wajah miring/samping, tampak belakang, atau pose terdistorsi.
    Structure YuNet face array:
    [x, y, w, h, rx, ry, lx, ly, nx, ny, rmx, rmy, lmx, lmy, score]
    """
    w = face[2]
    h = face[3]
    score = face[14]

    # 1. Kualitas deteksi skor minimum
    if score < 0.65:
        print(f"[PythonFace] Rejected face: low score {score:.2f}")
        return False, "Kualitas deteksi wajah kurang tinggi. Pastikan pencahayaan cukup."

    # 2. Proporsi aspek rasio bingkai wajah
    aspect_ratio = w / h if h > 0 else 0
    if aspect_ratio < 0.45 or aspect_ratio > 1.4:
        print(f"[PythonFace] Rejected face: abnormal aspect ratio {aspect_ratio:.2f}")
        return False, "Proporsi bingkai wajah tidak valid."

    # 3. Posisi landmark mata dan hidung
    rx, ry = face[4], face[5]    # Mata Kanan
    lx, ly = face[6], face[7]    # Mata Kiri
    nx, ny = face[8], face[9]    # Ujung Hidung

    # Jarak horizontal antar mata
    eye_dist_x = lx - rx
    if eye_dist_x <= 0.12 * w:
        print(f"[PythonFace] Rejected face: eyes too close / side profile (dx={eye_dist_x:.1f}, w={w:.1f})")
        return False, "Wajah harus menghadap lurus ke depan (bukan tampak samping)."

    # Hidung harus berada di antara koordinat X mata kanan dan mata kiri
    if not (min(rx, lx) <= nx <= max(rx, lx)):
        print(f"[PythonFace] Rejected face: nose outside eye span (rx={rx:.1f}, lx={lx:.1f}, nx={nx:.1f})")
        return False, "Wajah harus menghadap lurus ke depan."

    # Simetri mata-hidung (jika tampak samping/miring, hidung terlalu dekat ke satu mata)
    dist_right = abs(nx - rx)
    dist_left = abs(lx - nx)
    max_d = max(dist_right, dist_left)
    min_d = min(dist_right, dist_left)

    if max_d > 0:
        symmetry_ratio = min_d / max_d
        if symmetry_ratio < 0.25:
            print(f"[PythonFace] Rejected face: nose off-center / side view (symmetry={symmetry_ratio:.2f})")
            return False, "Posisikan wajah lurus menghadap kamera (tampak depan penuh)."

    return True, "OK"

def select_largest_valid_face(faces):
    """
    Mengambil wajah terbesar (terdekat dari kamera) yang memenuhi kriteria full face.
    """
    if faces is None or len(faces) == 0:
        return None, "Wajah tidak terdeteksi pada foto."

    # Urutkan dari yang berukuran area (w * h) terbesar ke terkecil
    faces_sorted = sorted(faces, key=lambda f: f[2] * f[3], reverse=True)

    # Cek wajah terbesar pertama
    for face in faces_sorted:
        is_valid, msg = is_frontal_full_face(face)
        if is_valid:
            return face, "OK"
        else:
            return None, msg

    return None, "Wajah tidak terdeteksi dengan jelas."

def detect_face_with_rotation(img):
    """
    Deteksi wajah terdekat & tampak depan dengan opsi rotasi otomatis jika gambar miring.
    Returns: (detected_face_object, rotated_image, message) or (None, img, message)
    """
    global detector
    h, w, _ = img.shape
    
    # Try 0 degrees
    detector.setInputSize((w, h))
    _, faces = detector.detect(img)
    if faces is not None and len(faces) > 0:
        best_face, msg = select_largest_valid_face(faces)
        if best_face is not None:
            print("[PythonFace] Frontal face detected at 0 degrees.")
            return best_face, img, "OK"
        else:
            last_msg = msg

    # Try 90 degrees Clockwise
    img_90 = cv2.rotate(img, cv2.ROTATE_90_CLOCKWISE)
    h_90, w_90, _ = img_90.shape
    detector.setInputSize((w_90, h_90))
    _, faces = detector.detect(img_90)
    if faces is not None and len(faces) > 0:
        best_face, msg = select_largest_valid_face(faces)
        if best_face is not None:
            print("[PythonFace] Frontal face detected at 90 degrees.")
            return best_face, img_90, "OK"
        else:
            last_msg = msg

    # Try 270 degrees (90 deg Counter Clockwise)
    img_270 = cv2.rotate(img, cv2.ROTATE_90_COUNTERCLOCKWISE)
    h_270, w_270, _ = img_270.shape
    detector.setInputSize((w_270, h_270))
    _, faces = detector.detect(img_270)
    if faces is not None and len(faces) > 0:
        best_face, msg = select_largest_valid_face(faces)
        if best_face is not None:
            print("[PythonFace] Frontal face detected at 270 degrees.")
            return best_face, img_270, "OK"
        else:
            last_msg = msg

    # Try 180 degrees
    img_180 = cv2.rotate(img, cv2.ROTATE_180)
    h_180, w_180, _ = img_180.shape
    detector.setInputSize((w_180, h_180))
    _, faces = detector.detect(img_180)
    if faces is not None and len(faces) > 0:
        best_face, msg = select_largest_valid_face(faces)
        if best_face is not None:
            print("[PythonFace] Frontal face detected at 180 degrees.")
            return best_face, img_180, "OK"
        else:
            last_msg = msg

    return None, img, last_msg if 'last_msg' in locals() else "Wajah tidak terdeteksi."

@app.post("/extract-embedding")
async def extract_embedding(file: UploadFile = File(...)):
    global recognizer
    
    try:
        contents = await file.read()
        
        # Open image with PIL to verify it's valid and read bytes
        try:
            pil_img = Image.open(io.BytesIO(contents))
            # Convert to RGB if PNG/RGBA
            if pil_img.mode != 'RGB':
                pil_img = pil_img.convert('RGB')
        except Exception as pil_e:
            raise HTTPException(status_code=400, detail=f"Invalid image format: {pil_e}")

        # Convert to OpenCV BGR image
        open_cv_image = np.array(pil_img)
        # Convert RGB to BGR for OpenCV
        img = cv2.cvtColor(open_cv_image, cv2.COLOR_RGB2BGR)

        # Detect face with rotation handling & full face validation
        face, aligned_img, msg = detect_face_with_rotation(img)
        
        if face is None:
            return JSONResponse(
                status_code=200,
                content={"success": False, "message": msg or "Face not detected in image."}
            )

        # Align and crop the face using OpenCV SFace built-in method
        face_aligned = recognizer.alignCrop(aligned_img, face)
        
        # Extract embedding (128-dimensional float32 vector)
        features = recognizer.feature(face_aligned)
        
        # Convert to list of floats
        embedding_list = features[0].tolist()

        print(f"[PythonFace] Embedding extracted successfully. Length: {len(embedding_list)}")

        return {
            "success": True,
            "embedding": embedding_list
        }

    except HTTPException as http_e:
        raise http_e
    except Exception as e:
        print(f"[PythonFace] Internal Server Error: {e}")
        return JSONResponse(
            status_code=500,
            content={"success": False, "message": f"Internal server error: {str(e)}"}
        )

if __name__ == "__main__":
    import uvicorn
    # Listen on port 5000
    uvicorn.run(app, host="0.0.0.0", port=5000)
