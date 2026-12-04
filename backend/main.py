from contextlib import asynccontextmanager
from io import BytesIO

from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from starlette.concurrency import run_in_threadpool
from PIL import Image, UnidentifiedImageError

from classifier import ClothingClassifier


# Taille maximale autorisee : 10 Mo
MAX_IMAGE_SIZE = 10 * 1024 * 1024


# Chargement du modele au demarrage du serveur
@asynccontextmanager
async def lifespan(app: FastAPI):

    app.state.classifier = ClothingClassifier()

    yield

    app.state.classifier = None


# Configuration de l'API
app = FastAPI(
    title="Market AI API",
    description="API intelligente de classification de vetements",
    version="1.0.0",
    lifespan=lifespan,
)


# Autoriser les requetes Flutter Web en developpement
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


# Route principale
@app.get("/")
def home():

    return {
        "application": "Market AI API",
        "status": "online",
        "model": "openai/clip-vit-base-patch32",
    }


# Verification de l'etat du serveur
@app.get("/health")
def health():

    return {
        "status": "healthy",
        "model_loaded": app.state.classifier is not None,
    }


# Classification automatique d'un vetement
@app.post("/classify")
async def classify_clothing(
    file: UploadFile = File(...)
):

    # Verification du type de fichier
    if not file.content_type or not file.content_type.startswith("image/"):

        raise HTTPException(
            status_code=400,
            detail="Le fichier doit etre une image.",
        )

    try:

        # Lecture limitee de l'image
        contents = await file.read(MAX_IMAGE_SIZE + 1)

        if len(contents) > MAX_IMAGE_SIZE:

            raise HTTPException(
                status_code=413,
                detail="L'image ne doit pas depasser 10 Mo.",
            )

        # Ouverture et validation de l'image
        with Image.open(BytesIO(contents)) as uploaded_image:

            image = uploaded_image.convert("RGB")

        # Classification par intelligence artificielle
        result = await run_in_threadpool(
            app.state.classifier.classify,
            image,
        )

        return {
            "success": True,
            "filename": file.filename,
            **result,
        }

    except HTTPException:
        raise

    except (
        UnidentifiedImageError,
        Image.DecompressionBombError,
        OSError,
    ):

        raise HTTPException(
            status_code=400,
            detail="Image invalide ou illisible.",
        )

    except Exception as error:

        print(f"Erreur de classification : {error}")

        raise HTTPException(
            status_code=500,
            detail="Erreur pendant l'analyse de l'image.",
        )

    finally:

        await file.close()