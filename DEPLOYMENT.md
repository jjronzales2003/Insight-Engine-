# Insight Engine - Deployment Guide

## Pre-Deployment Checklist

- [ ] All tests passing
- [ ] Code reviewed and approved
- [ ] Environment variables configured
- [ ] Database backups in place
- [ ] SSL certificates ready
- [ ] Monitoring setup complete

## Database Deployment

### MongoDB Atlas Setup

1. Create cluster on MongoDB Atlas
2. Set up network access
3. Create database user
4. Get connection string
5. Update MONGODB_URI in production .env

### Database Migrations

```javascript
// Run migration scripts
node scripts/migrate.js
```

## Backend Deployment

### AWS EC2

1. Launch Ubuntu instance
2. Install Node.js and dependencies
3. Clone repository
4. Install packages: `npm install`
5. Set environment variables
6. Use PM2 for process management:
   ```bash
   npm install -g pm2
   pm2 start src/index.js --name "insight-backend"
   pm2 startup
   pm2 save
   ```
7. Configure Nginx reverse proxy
8. Set up SSL with Let's Encrypt

### Heroku

```bash
heroku create insight-engine-backend
heroku config:set MONGODB_URI=...
git push heroku main
```

## Frontend Deployment

### Mobile App Deployment - Android (Google Play Store)

1. Generate signed APK:
   ```bash
   cd mobile
   flutter build apk --release
   ```
2. Create Play Store account
3. Upload APK
4. Fill in store listing
5. Submit for review

### Mobile App Deployment - iOS (Apple App Store)

1. Join Apple Developer Program
2. Create certificates and profiles
3. Build IPA:
   ```bash
   cd mobile
   flutter build ipa --release
   ```
4. Upload via TestFlight
5. Submit for review

## AI Engine Deployment

### AWS Lambda

1. Package function
2. Set up API Gateway
3. Configure environment variables
4. Deploy function

### Google Cloud Functions

1. Deploy function
2. Set trigger URL
3. Configure services
4. Test endpoint

## Monitoring & Logging

### Application Monitoring

- **Backend**: New Relic, DataDog
- **Mobile**: Firebase Crashlytics

### Log Aggregation

- **Elasticsearch/Kibana**
- **CloudWatch**
- **Stackdriver Logging**

### Alerting

```javascript
// Set up alerts for:
- Error rates > 1%
- Response time > 2s
- Database connection failures
- Memory usage > 80%
```

## Security Hardening

### Backend

- [ ] Enable CORS properly
- [ ] Implement rate limiting
- [ ] Use HTTPS only
- [ ] Hash passwords with bcrypt
- [ ] Implement JWT expiration
- [ ] Validate all inputs
- [ ] Use environment variables for secrets
- [ ] Enable MongoDB encryption

### Mobile

- [ ] HTTPS enforcement
- [ ] Secure token storage
- [ ] Input validation
- [ ] API endpoint validation
- [ ] Dependency scanning

### Database

- [ ] Enable authentication
- [ ] Configure network access
- [ ] Set up backups
- [ ] Use connection pooling
- [ ] Enable audit logging

## Performance Optimization

### Backend

```javascript
// Use caching
const redis = require("redis");
const client = redis.createClient();

// Enable compression
app.use(compression());

// Database indexing
db.reviews.createIndex({ business: 1, createdAt: -1 });
```

### Mobile

```dart
// Efficient data fetching
Future<List<Business>> getBusinesses() async {
  // Implement caching and pagination
}

// Optimize images
CachedNetworkImage(imageUrl: url);
```

### AI Engine

```python
# Batch processing
results = analyzer.analyze_batch(reviews)

# Model caching
@functools.lru_cache(maxsize=128)
def get_model():
    return load_model()
```

## Disaster Recovery

### Backup Strategy

- Daily automated backups
- Weekly full backups
- Monthly archival backups
- Test restore procedures

### RTO/RPO

- Recovery Time Objective: 4 hours
- Recovery Point Objective: 1 hour

### Failover Procedure

1. Detect failure
2. Promote backup database
3. Update connection strings
4. Verify data integrity
5. Monitor application

## Scaling Strategy

### Database Scaling

- Read replicas for queries
- Sharding for large datasets
- Connection pooling

### Application Scaling

- Horizontal scaling with load balancer
- Auto-scaling policies
- Cache layer (Redis)

### AI Engine Scaling

- Parallel processing
- Queue system (Celery)
- Model serving (TensorFlow Serving)

## Post-Deployment

- [ ] Smoke tests on production
- [ ] Monitor error rates
- [ ] Check performance metrics
- [ ] Verify all features work
- [ ] Test user workflows on iOS and Android
- [ ] Verify push notifications
- [ ] Test offline functionality

## Rollback Plan

If issues detected:

1. Stop deployment
2. Revert to previous version
3. Notify stakeholders
4. Investigate root cause
5. Plan fix and redeploy

## Documentation

Update deployment docs with:

- Deployment date and version
- Notable changes
- Configuration changes
- Known issues

## Support

For deployment issues:

- Check logs: `pm2 logs`
- Monitor: `pm2 monit`
- Restart service: `pm2 restart all`
- Contact DevOps team
