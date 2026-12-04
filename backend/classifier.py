import torch
from PIL import Image
from transformers import CLIPModel, CLIPProcessor


class ClothingClassifier:

    MODEL_NAME = "openai/clip-vit-base-patch32"

    def __init__(self):

        print("Chargement du modele IA CLIP...")

        # Utilisation du processeur CPU
        self.device = torch.device("cpu")

        # Chargement du modele preentraine
        self.model = CLIPModel.from_pretrained(
            self.MODEL_NAME
        ).to(self.device)

        self.processor = CLIPProcessor.from_pretrained(
            self.MODEL_NAME
        )

        self.model.eval()

        # Categories disponibles dans Market
        self.categories = {
            "Haut": (
                "a photo of a t-shirt, shirt, "
                "blouse, sweater or hoodie"
            ),
            "Pantalon": (
                "a photo of long trousers or denim jeans"
            ),
            "Short": (
                "a photo of shorts or bermuda shorts"
            ),
            "Veste": (
                "a photo of a jacket, blazer or coat"
            ),
            "Robe": (
                "a photo of a dress"
            ),
            "Jupe": (
                "a photo of a skirt"
            ),
            "Chaussures": (
                "a photo of shoes, sneakers or boots"
            ),
            "Accessoire": (
                "a photo of a handbag, hat, belt or scarf"
            ),
        }

        print("Modele IA charge avec succes.")

    def classify(self, image: Image.Image) -> dict:

        # Conversion de l'image au format RGB
        image = image.convert("RGB")

        labels = list(self.categories.keys())
        descriptions = list(self.categories.values())

        # Preparation des donnees pour le modele
        inputs = self.processor(
            text=descriptions,
            images=image,
            return_tensors="pt",
            padding=True,
        )

        inputs = {
            key: value.to(self.device)
            for key, value in inputs.items()
        }

        # Prediction sans calcul de gradients
        with torch.inference_mode():

            outputs = self.model(**inputs)

            probabilities = (
                outputs.logits_per_image
                .softmax(dim=1)[0]
            )

        # Recuperation de la meilleure prediction
        best_index = probabilities.argmax().item()

        category = labels[best_index]

        confidence = probabilities[best_index].item()

        # Recuperation des scores de toutes les categories
        scores = {
            label: round(
                probabilities[index].item() * 100,
                2
            )
            for index, label in enumerate(labels)
        }

        # Resultat retourne au backend
        return {
            "category": category,
            "confidence": round(confidence * 100, 2),
            "scores": scores,
            "model": self.MODEL_NAME,
        }