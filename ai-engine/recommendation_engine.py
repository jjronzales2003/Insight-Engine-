class RecommendationEngine:
    def __init__(self):
        self.quality_keywords = ['excellent', 'great', 'good', 'best', 'amazing', 'perfect']
        self.service_keywords = ['friendly', 'helpful', 'professional', 'courteous', 'attentive']
        self.improvement_keywords = ['slow', 'poor', 'bad', 'worse', 'needs', 'improve', 'issue', 'problem']
    
    def generate(self, business_id, reviews):
        """
        Generate recommendations based on reviews
        Returns list of actionable recommendations
        """
        recommendations = []
        
        if not reviews:
            return recommendations
        
        # Analyze reviews for common patterns
        quality_mentions = 0
        service_mentions = 0
        improvement_mentions = 0
        
        for review in reviews:
            content = review.get('content', '').lower()
            
            for keyword in self.quality_keywords:
                if keyword in content:
                    quality_mentions += 1
            
            for keyword in self.service_keywords:
                if keyword in content:
                    service_mentions += 1
            
            for keyword in self.improvement_keywords:
                if keyword in content:
                    improvement_mentions += 1
        
        # Generate recommendations
        if quality_mentions > len(reviews) * 0.6:
            recommendations.append('Maintain your product quality - customers consistently praise it')
        
        if service_mentions > len(reviews) * 0.5:
            recommendations.append('Your service quality is a strong point - continue training staff')
        
        if improvement_mentions > len(reviews) * 0.3:
            recommendations.append('Address mentioned issues to improve customer satisfaction')
        
        if not recommendations:
            recommendations.append('Continue monitoring customer feedback for improvement opportunities')
        
        return recommendations
    
    def get_next_steps(self, business_id, reviews):
        """Provide specific action items"""
        steps = []
        
        # Analyze ratings distribution
        ratings = [review.get('rating', 0) for review in reviews if review.get('rating')]
        if ratings:
            avg_rating = sum(ratings) / len(ratings)
            
            if avg_rating < 3.0:
                steps.append('Priority: Investigate low ratings and address core issues')
            elif avg_rating < 4.0:
                steps.append('Focus on identifying and fixing identified weaknesses')
            else:
                steps.append('Maintain current quality standards and explore growth opportunities')
        
        return steps
