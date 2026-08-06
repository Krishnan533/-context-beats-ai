try:
    from vaderSentiment.vaderSentiment import SentimentIntensityAnalyzer
    analyzer = SentimentIntensityAnalyzer()
except ImportError:
    analyzer = None

class NLPService:
    @staticmethod
    def classify_mood_text(text: str) -> dict:
        """
        Classifies free text into one of 5 distinct mood labels:
        happy / sad / stressed / neutral / excited.
        """
        if not text or not text.strip():
            return {
                "mood": "neutral",
                "compound_score": 0.0,
                "confidence": 1.0,
                "keywords": []
            }

        text_lower = text.lower()

        # Keyword rules for precision
        excited_kws = ["excited", "hyped", "pumped", "workout", "gym", "party", "thrilled", "can't wait", "awesome!"]
        stressed_kws = ["stressed", "exhausted", "deadline", "overwhelmed", "anxious", "tired", "busy", "hectic", "pressure"]
        sad_kws = ["sad", "lonely", "depressed", "heartbroken", "down", "crying", "miss", "gloomy"]
        happy_kws = ["happy", "great", "joy", "cheerful", "sunny", "wonderful", "loving", "peaceful", "good"]

        matched_kws = []
        if any(kw in text_lower for kw in excited_kws):
            matched_kws = [kw for kw in excited_kws if kw in text_lower]
            return {"mood": "excited", "compound_score": 0.8, "keywords": matched_kws}
        
        if any(kw in text_lower for kw in stressed_kws):
            matched_kws = [kw for kw in stressed_kws if kw in text_lower]
            return {"mood": "stressed", "compound_score": -0.6, "keywords": matched_kws}

        if any(kw in text_lower for kw in sad_kws):
            matched_kws = [kw for kw in sad_kws if kw in text_lower]
            return {"mood": "sad", "compound_score": -0.7, "keywords": matched_kws}

        if any(kw in text_lower for kw in happy_kws):
            matched_kws = [kw for kw in happy_kws if kw in text_lower]
            return {"mood": "happy", "compound_score": 0.7, "keywords": matched_kws}

        # VADER fallback scoring
        compound = 0.0
        if analyzer:
            scores = analyzer.polarity_scores(text)
            compound = scores.get("compound", 0.0)

        if compound >= 0.5:
            classified = "excited"
        elif compound >= 0.1:
            classified = "happy"
        elif compound <= -0.4:
            classified = "sad"
        elif compound < -0.05:
            classified = "stressed"
        else:
            classified = "neutral"

        return {
            "mood": classified,
            "compound_score": round(compound, 2),
            "keywords": matched_kws
        }

    @classmethod
    def analyze_mood_text(cls, text: str) -> dict:
        res = cls.classify_mood_text(text)
        target_energy = 0.5
        if res["mood"] in ["excited", "happy"]:
            target_energy = 0.85
        elif res["mood"] in ["stressed", "sad"]:
            target_energy = 0.3

        return {
            "sentiment_score": res["compound_score"],
            "sentiment_label": res["mood"],
            "detected_moods": [res["mood"]],
            "target_energy": target_energy,
            "keywords_extracted": res["keywords"]
        }
