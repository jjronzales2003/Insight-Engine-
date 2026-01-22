from textblob import TextBlob
import nltk
from nltk.corpus import stopwords
from nltk.tokenize import word_tokenize

# Download required NLTK data
try:
    nltk.data.find('tokenizers/punkt')
except LookupError:
    nltk.download('punkt')

try:
    nltk.data.find('corpora/stopwords')
except LookupError:
    nltk.download('stopwords')

class SentimentAnalyzer:
    def __init__(self):
        self.stop_words = set(stopwords.words('english'))
    
    def analyze(self, text):
        """
        Analyze sentiment of text
        Returns: {
            'sentiment': 'positive'|'negative'|'neutral',
            'score': float [-1, 1],
            'confidence': float [0, 1]
        }
        """
        if not text or not isinstance(text, str):
            return {
                'sentiment': 'neutral',
                'score': 0.0,
                'confidence': 0.0
            }
        
        # Use TextBlob for sentiment analysis
        blob = TextBlob(text)
        polarity = blob.sentiment.polarity
        subjectivity = blob.sentiment.subjectivity
        
        # Determine sentiment
        if polarity > 0.1:
            sentiment = 'positive'
        elif polarity < -0.1:
            sentiment = 'negative'
        else:
            sentiment = 'neutral'
        
        # Confidence is based on subjectivity
        confidence = abs(polarity)
        
        return {
            'sentiment': sentiment,
            'score': round(polarity, 3),
            'confidence': round(confidence, 3)
        }
    
    def analyze_batch(self, texts):
        """Analyze multiple texts"""
        return [self.analyze(text) for text in texts]
