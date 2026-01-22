import os
from flask import Flask, request, jsonify
from flask_cors import CORS
from sentiment_analyzer import SentimentAnalyzer
from recommendation_engine import RecommendationEngine
import logging

app = Flask(__name__)
CORS(app)

# Initialize AI components
sentiment_analyzer = SentimentAnalyzer()
recommendation_engine = RecommendationEngine()

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

@app.route('/api/health', methods=['GET'])
def health_check():
    return jsonify({'status': 'OK', 'message': 'AI Engine is running'}), 200

@app.route('/api/analyze-sentiment', methods=['POST'])
def analyze_sentiment():
    """
    Analyze sentiment of reviews
    Expected JSON: { "reviews": [{"text": "...", "id": "..."}, ...] }
    """
    try:
        data = request.json
        reviews = data.get('reviews', [])
        
        if not reviews:
            return jsonify({'error': 'No reviews provided'}), 400
        
        results = []
        for review in reviews:
            sentiment_result = sentiment_analyzer.analyze(review['text'])
            results.append({
                'id': review.get('id'),
                'text': review['text'],
                'sentiment': sentiment_result['sentiment'],
                'score': sentiment_result['score'],
                'confidence': sentiment_result['confidence']
            })
        
        return jsonify({
            'success': True,
            'results': results,
            'total_analyzed': len(results)
        }), 200
    
    except Exception as e:
        logger.error(f'Sentiment analysis error: {str(e)}')
        return jsonify({'error': str(e)}), 500

@app.route('/api/get-recommendations', methods=['POST'])
def get_recommendations():
    """
    Get AI recommendations based on business reviews
    Expected JSON: { "business_id": "...", "reviews": [...] }
    """
    try:
        data = request.json
        business_id = data.get('business_id')
        reviews = data.get('reviews', [])
        
        recommendations = recommendation_engine.generate(business_id, reviews)
        
        return jsonify({
            'success': True,
            'business_id': business_id,
            'recommendations': recommendations
        }), 200
    
    except Exception as e:
        logger.error(f'Recommendation error: {str(e)}')
        return jsonify({'error': str(e)}), 500

@app.route('/api/analyze-business-reviews', methods=['POST'])
def analyze_business_reviews():
    """
    Comprehensive analysis of business reviews
    """
    try:
        data = request.json
        business_id = data.get('business_id')
        reviews = data.get('reviews', [])
        
        # Analyze sentiments
        sentiment_results = [
            sentiment_analyzer.analyze(review['content'])
            for review in reviews
        ]
        
        # Calculate statistics
        positive_count = sum(1 for r in sentiment_results if r['sentiment'] == 'positive')
        negative_count = sum(1 for r in sentiment_results if r['sentiment'] == 'negative')
        neutral_count = sum(1 for r in sentiment_results if r['sentiment'] == 'neutral')
        
        avg_score = sum(r['score'] for r in sentiment_results) / len(sentiment_results) if sentiment_results else 0
        
        insights = {
            'business_id': business_id,
            'total_reviews': len(reviews),
            'sentiment_distribution': {
                'positive': positive_count,
                'negative': negative_count,
                'neutral': neutral_count
            },
            'average_sentiment_score': round(avg_score, 2),
            'recommendations': recommendation_engine.generate(business_id, reviews),
            'common_themes': _extract_themes(reviews)
        }
        
        return jsonify({'success': True, 'insights': insights}), 200
    
    except Exception as e:
        logger.error(f'Business analysis error: {str(e)}')
        return jsonify({'error': str(e)}), 500

def _extract_themes(reviews):
    """Extract common themes from reviews"""
    themes = {}
    keywords = ['quality', 'service', 'price', 'location', 'friendly', 'clean', 'fresh']
    
    for review in reviews:
        content = review.get('content', '').lower()
        for keyword in keywords:
            if keyword in content:
                themes[keyword] = themes.get(keyword, 0) + 1
    
    return sorted(themes.items(), key=lambda x: x[1], reverse=True)[:5]

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5001, debug=True)
