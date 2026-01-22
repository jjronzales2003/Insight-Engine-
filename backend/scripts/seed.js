// Seed data for Insight Engine Firestore
// This script populates test data across all collections

const admin = require('firebase-admin');
const bcrypt = require('bcryptjs');
require('dotenv').config();

// Initialize Firebase (uses admin SDK)
if (!admin.apps.length) {
  const serviceAccount = require('../firebase-service-account.json');
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
    databaseURL: process.env.FIREBASE_DATABASE_URL
  });
}

const db = admin.firestore();

// ==========================================
// SEED DATA
// ==========================================

const seedData = {
  categories: [
    { name: 'Restaurant', description: 'Dining establishments', icon: '🍽️' },
    { name: 'Hotel/Resort', description: 'Accommodations', icon: '🏨' },
    { name: 'Tour Guide', description: 'Tour services', icon: '🧭' },
    { name: 'Shop/Retail', description: 'Shopping venues', icon: '🛍️' },
    { name: 'Beach', description: 'Beach destinations', icon: '🏖️' },
    { name: 'Cultural Site', description: 'Historical/cultural places', icon: '🏛️' },
    { name: 'Market', description: 'Markets and vendors', icon: '🏪' },
    { name: 'Activity', description: 'Recreation & sports', icon: '⛹️' }
  ],

  users: [
    // ========== ADMIN USERS ==========
    {
      name: 'Admin User',
      username: 'admin',
      email: 'admin@insight.com',
      password: 'admin123',
      role: 'admin',
      phone: '+63912345600',
      location: 'Guimaras Provincial Capitol',
      profilePicture: 'https://via.placeholder.com/150?text=Admin'
    },
    {
      name: 'John Admin',
      username: 'johnadmin',
      email: 'john.admin@insight.com',
      password: 'admin123',
      role: 'admin',
      phone: '+63912345601',
      location: 'Tourism Office',
      profilePicture: 'https://via.placeholder.com/150?text=John'
    },

    // ========== REGULAR USERS ==========
    {
      name: 'Juan Dela Cruz',
      username: 'juandc',
      email: 'juan@example.com',
      password: 'password123',
      role: 'consumer',
      phone: '+63912345678',
      location: 'Buenavista',
      profilePicture: 'https://via.placeholder.com/150?text=Juan'
    },
    {
      name: 'Maria Santos',
      username: 'mariasantos',
      email: 'maria@example.com',
      password: 'password123',
      role: 'consumer',
      phone: '+63912345679',
      location: 'Jordan',
      profilePicture: 'https://via.placeholder.com/150?text=Maria'
    },
    {
      name: 'Pedro Lopez',
      username: 'pedrolopez',
      email: 'pedro@example.com',
      password: 'password123',
      role: 'consumer',
      phone: '+63912345680',
      location: 'Nueva Valencia',
      profilePicture: 'https://via.placeholder.com/150?text=Pedro'
    },
    {
      name: 'Ana Garcia',
      username: 'anagarcia',
      email: 'ana@example.com',
      password: 'password123',
      role: 'business_owner',
      phone: '+63912345681',
      businessName: 'Guimaras Island Cafe',
      businessType: 'Restaurant',
      profilePicture: 'https://via.placeholder.com/150?text=Ana'
    },
    {
      name: 'Luis Reyes',
      username: 'luisreyes',
      email: 'luis@example.com',
      password: 'password123',
      role: 'business_owner',
      phone: '+63912345682',
      businessName: 'Tropic Beach Resort',
      businessType: 'Hotel',
      profilePicture: 'https://via.placeholder.com/150?text=Luis'
    },
    {
      name: 'Dr. Bob Smith',
      username: 'drbob',
      email: 'bob@example.com',
      password: 'password123',
      role: 'lgu_officer',
      phone: '+63912345683',
      location: 'Buenavista Municipal Hall',
      profilePicture: 'https://via.placeholder.com/150?text=Bob'
    }
  ],

  businesses: [
    {
      name: 'Guimaras Island Cafe',
      type: 'Restaurant',
      description: 'Fresh seafood and traditional Guimaras cuisine',
      location: 'Barangay Poblacion, Buenavista',
      municipality: 'Buenavista',
      contact: '+63912345681',
      email: 'cafe@example.com',
      website: 'www.guimarasislandcafe.com',
      averageRating: 4.6,
      totalReviews: 16,
      verified: true,
      image: 'https://via.placeholder.com/300x200?text=Island+Cafe',
      ownerEmail: 'ana@example.com'
    },
    {
      name: 'Tropic Beach Resort',
      type: 'Hotel/Resort',
      description: 'Beachfront resort with water activities',
      location: 'Barangay Mandalagan, Buenavista',
      municipality: 'Buenavista',
      contact: '+63912345682',
      email: 'resort@example.com',
      website: 'www.tropicbeachresort.com',
      averageRating: 4.4,
      totalReviews: 12,
      verified: true,
      image: 'https://via.placeholder.com/300x200?text=Tropic+Resort',
      ownerEmail: 'luis@example.com'
    },
    {
      name: 'Local Souvenirs Hub',
      type: 'Shop/Retail',
      description: 'Authentic Guimaras souvenirs and handicrafts',
      location: 'Main Street, Buenavista',
      municipality: 'Buenavista',
      contact: '+63912345684',
      email: 'souvenirs@example.com',
      website: null,
      averageRating: 4.2,
      totalReviews: 8,
      verified: false,
      image: 'https://via.placeholder.com/300x200?text=Souvenirs',
      ownerEmail: null
    },
    {
      name: 'Fresh Seafood Market',
      type: 'Market',
      description: 'Daily fresh catch from local fishermen',
      location: 'Public Market, Jordan',
      municipality: 'Jordan',
      contact: '+63912345685',
      email: null,
      website: null,
      averageRating: 4.0,
      totalReviews: 9,
      verified: false,
      image: 'https://via.placeholder.com/300x200?text=Seafood+Market',
      ownerEmail: null
    },
    {
      name: 'Adventure Tours Co',
      type: 'Tour Guide',
      description: 'Island hopping and snorkeling tours',
      location: 'Jordan Port, Jordan',
      municipality: 'Jordan',
      contact: '+63912345686',
      email: 'tours@example.com',
      website: 'www.adventuretoursguimaras.com',
      averageRating: 4.7,
      totalReviews: 14,
      verified: true,
      image: 'https://via.placeholder.com/300x200?text=Adventure+Tours',
      ownerEmail: null
    },
    {
      name: 'Jordan Beach Hotel',
      type: 'Hotel/Resort',
      description: 'Comfortable rooms with beach access',
      location: 'Barangay Sambul, Jordan',
      municipality: 'Jordan',
      contact: '+63912345687',
      email: 'jhotel@example.com',
      website: null,
      averageRating: 4.3,
      totalReviews: 11,
      verified: true,
      image: 'https://via.placeholder.com/300x200?text=Jordan+Hotel',
      ownerEmail: null
    },
    {
      name: 'Mango Farm Restaurant',
      type: 'Restaurant',
      description: 'Farm-to-table dining with local produce',
      location: 'Nueva Valencia, Nueva Valencia',
      municipality: 'Nueva Valencia',
      contact: '+63912345688',
      email: 'mango@example.com',
      website: null,
      averageRating: 4.5,
      totalReviews: 10,
      verified: true,
      image: 'https://via.placeholder.com/300x200?text=Mango+Farm',
      ownerEmail: null
    },
    {
      name: 'Nueva Valencia Cultural Center',
      type: 'Cultural Site',
      description: 'Museum showcasing local heritage',
      location: 'Municipal Hall, Nueva Valencia',
      municipality: 'Nueva Valencia',
      contact: '+63912345689',
      email: null,
      website: null,
      averageRating: 4.1,
      totalReviews: 7,
      verified: true,
      image: 'https://via.placeholder.com/300x200?text=Cultural+Center',
      ownerEmail: null
    },
    {
      name: 'Craft Shop Nueva',
      type: 'Shop/Retail',
      description: 'Local artisans and handmade crafts',
      location: 'Nueva Valencia, Nueva Valencia',
      municipality: 'Nueva Valencia',
      contact: '+63912345690',
      email: null,
      website: null,
      averageRating: 4.0,
      totalReviews: 6,
      verified: false,
      image: 'https://via.placeholder.com/300x200?text=Craft+Shop',
      ownerEmail: null
    },
    {
      name: 'San Lorenzo Beach Resort',
      type: 'Hotel/Resort',
      description: 'Luxury beachfront resort with spa',
      location: 'San Lorenzo, San Lorenzo',
      municipality: 'San Lorenzo',
      contact: '+63912345691',
      email: 'slresort@example.com',
      website: 'www.sanlorenzobeachresort.com',
      averageRating: 4.8,
      totalReviews: 18,
      verified: true,
      image: 'https://via.placeholder.com/300x200?text=SL+Resort',
      ownerEmail: null
    },
    {
      name: 'Island Explorer Tours',
      type: 'Tour Guide',
      description: 'Professional guides for island exploration',
      location: 'San Lorenzo Port, San Lorenzo',
      municipality: 'San Lorenzo',
      contact: '+63912345692',
      email: 'explorer@example.com',
      website: null,
      averageRating: 4.6,
      totalReviews: 13,
      verified: true,
      image: 'https://via.placeholder.com/300x200?text=Explorer+Tours',
      ownerEmail: null
    },
    {
      name: 'Local Food Court',
      type: 'Restaurant',
      description: 'Various food stalls with local dishes',
      location: 'San Lorenzo Market, San Lorenzo',
      municipality: 'San Lorenzo',
      contact: '+63912345693',
      email: null,
      website: null,
      averageRating: 3.9,
      totalReviews: 8,
      verified: false,
      image: 'https://via.placeholder.com/300x200?text=Food+Court',
      ownerEmail: null
    }
  ],

  reviews: [
    // Guimaras Island Cafe reviews
    { business: 'Guimaras Island Cafe', author: 'juan@example.com', rating: 5, title: 'Best lunch spot in Guimaras!', content: 'The fresh seafood and friendly service made our visit amazing. Highly recommend!', sentiment: 'positive', sentimentScore: 0.95 },
    { business: 'Guimaras Island Cafe', author: 'maria@example.com', rating: 4, title: 'Great food, slightly pricey', content: 'Food quality is excellent but prices are a bit high for locals.', sentiment: 'positive', sentimentScore: 0.75 },
    { business: 'Guimaras Island Cafe', author: 'pedro@example.com', rating: 5, title: 'Unforgettable dining experience', content: 'Perfect ambiance, delicious food, and amazing service. Worth every peso!', sentiment: 'positive', sentimentScore: 0.98 },
    { business: 'Guimaras Island Cafe', author: 'juan@example.com', rating: 3, title: 'Good but wait was long', content: 'Food is good but we had to wait 45 minutes on a weekend.', sentiment: 'neutral', sentimentScore: 0.55 },

    // Tropic Beach Resort reviews
    { business: 'Tropic Beach Resort', author: 'maria@example.com', rating: 5, title: 'Paradise found!', content: 'Beautiful beach, clean rooms, excellent staff. Definitely coming back!', sentiment: 'positive', sentimentScore: 0.96 },
    { business: 'Tropic Beach Resort', author: 'pedro@example.com', rating: 4, title: 'Nice resort, good value', content: 'Clean facilities, friendly staff, reasonable prices for a beachfront resort.', sentiment: 'positive', sentimentScore: 0.8 },
    { business: 'Tropic Beach Resort', author: 'juan@example.com', rating: 4, title: 'Great beach but limited activities', content: 'Beautiful beach but would like more water sports options.', sentiment: 'positive', sentimentScore: 0.7 },

    // Adventure Tours Co reviews
    { business: 'Adventure Tours Co', author: 'juan@example.com', rating: 5, title: 'Best tour ever!', content: 'Our guide was knowledgeable and fun. Saw amazing marine life. Highly recommended!', sentiment: 'positive', sentimentScore: 0.97 },
    { business: 'Adventure Tours Co', author: 'maria@example.com', rating: 5, title: 'Professional and safe', content: 'Professional guides, quality equipment, and safe practices throughout.', sentiment: 'positive', sentimentScore: 0.95 },
    { business: 'Adventure Tours Co', author: 'pedro@example.com', rating: 4, title: 'Good tour, a bit crowded', content: 'Enjoyed the tour but there were too many people on the boat.', sentiment: 'positive', sentimentScore: 0.7 },

    // San Lorenzo Beach Resort reviews
    { business: 'San Lorenzo Beach Resort', author: 'juan@example.com', rating: 5, title: 'Luxury at its finest', content: 'Exceeded all expectations. Luxury rooms, excellent spa, impeccable service.', sentiment: 'positive', sentimentScore: 0.98 },
    { business: 'San Lorenzo Beach Resort', author: 'maria@example.com', rating: 5, title: 'Perfect honeymoon destination', content: 'Romantic, beautiful, and every detail was perfect. Thank you!', sentiment: 'positive', sentimentScore: 0.97 },
    { business: 'San Lorenzo Beach Resort', author: 'pedro@example.com', rating: 4, title: 'Luxury but expensive', content: 'Great quality but very expensive. Worth it for special occasions.', sentiment: 'positive', sentimentScore: 0.75 },

    // Jordan Beach Hotel reviews
    { business: 'Jordan Beach Hotel', author: 'juan@example.com', rating: 4, title: 'Comfortable and convenient', content: 'Nice rooms, good breakfast, convenient location near the beach.', sentiment: 'positive', sentimentScore: 0.8 },
    { business: 'Jordan Beach Hotel', author: 'maria@example.com', rating: 4, title: 'Good value for money', content: 'Clean rooms, friendly staff, reasonable prices. Good for families.', sentiment: 'positive', sentimentScore: 0.8 },

    // Fresh Seafood Market reviews
    { business: 'Fresh Seafood Market', author: 'juan@example.com', rating: 4, title: 'Fresh and affordable', content: 'Very fresh fish and seafood at great prices. Best place to buy.', sentiment: 'positive', sentimentScore: 0.85 },
    { business: 'Fresh Seafood Market', author: 'maria@example.com', rating: 5, title: 'Daily fresh catch', content: 'Always has the freshest seafood in town. Friendly vendors!', sentiment: 'positive', sentimentScore: 0.9 },

    // Mango Farm Restaurant reviews
    { business: 'Mango Farm Restaurant', author: 'pedro@example.com', rating: 5, title: 'Farm to table excellence', content: 'Incredible fresh ingredients, unique dishes, beautiful garden setting.', sentiment: 'positive', sentimentScore: 0.96 },
    { business: 'Mango Farm Restaurant', author: 'juan@example.com', rating: 4, title: 'Good food, romantic ambiance', content: 'Food is fresh and delicious. Great place for a romantic dinner.', sentiment: 'positive', sentimentScore: 0.85 },

    // Island Explorer Tours reviews
    { business: 'Island Explorer Tours', author: 'maria@example.com', rating: 5, title: 'Professional guides', content: 'Knowledgeable guides, well-organized tours, amazing experience!', sentiment: 'positive', sentimentScore: 0.96 },
    { business: 'Island Explorer Tours', author: 'pedro@example.com', rating: 4, title: 'Great tour, good price', content: 'Excellent tour at reasonable prices. Highly recommended!', sentiment: 'positive', sentimentScore: 0.85 },

    // Local Souvenirs Hub reviews
    { business: 'Local Souvenirs Hub', author: 'juan@example.com', rating: 4, title: 'Authentic souvenirs', content: 'Nice variety of authentic Guimaras souvenirs at fair prices.', sentiment: 'positive', sentimentScore: 0.8 },
    { business: 'Local Souvenirs Hub', author: 'maria@example.com', rating: 3, title: 'Okay but limited selection', content: 'Some nice items but selection is limited for souvenirs.', sentiment: 'neutral', sentimentScore: 0.6 },

    // Nueva Valencia Cultural Center reviews
    { business: 'Nueva Valencia Cultural Center', author: 'pedro@example.com', rating: 4, title: 'Interesting local history', content: 'Great place to learn about local heritage. Well-maintained museum.', sentiment: 'positive', sentimentScore: 0.8 },
    { business: 'Nueva Valencia Cultural Center', author: 'juan@example.com', rating: 4, title: 'Educational and informative', content: 'Very informative exhibits about Guimaras history and culture.', sentiment: 'positive', sentimentScore: 0.8 },

    // Craft Shop Nueva reviews
    { business: 'Craft Shop Nueva', author: 'maria@example.com', rating: 4, title: 'Beautiful handmade items', content: 'Lovely handcrafted items made by local artisans. Great quality!', sentiment: 'positive', sentimentScore: 0.85 },

    // Local Food Court reviews
    { business: 'Local Food Court', author: 'juan@example.com', rating: 4, title: 'Variety of local dishes', content: 'Good variety of local food options at affordable prices.', sentiment: 'positive', sentimentScore: 0.75 },
    { business: 'Local Food Court', author: 'pedro@example.com', rating: 3, title: 'Okay food, busy place', content: 'Food is decent but it gets very crowded during meal times.', sentiment: 'neutral', sentimentScore: 0.6 },
  ]
};

// ==========================================
// SEED FUNCTIONS
// ==========================================

async function seedCategories() {
  console.log('📁 Seeding categories...');
  const batch = db.batch();
  
  for (const cat of seedData.categories) {
    const docRef = db.collection('categories').doc();
    batch.set(docRef, {
      ...cat,
      createdAt: admin.firestore.Timestamp.now()
    });
  }
  
  await batch.commit();
  console.log(`✅ ${seedData.categories.length} categories created`);
}

async function seedUsers() {
  console.log('👥 Seeding users...');
  const userIds = {};
  
  for (const user of seedData.users) {
    const hashedPassword = await bcrypt.hash(user.password, 10);
    const userData = {
      name: user.name,
      username: user.username || user.email.split('@')[0], // Add username field
      email: user.email,
      password: hashedPassword,
      role: user.role,
      phone: user.phone,
      profilePicture: user.profilePicture,
      ...(user.location && { location: user.location }),
      ...(user.businessName && { businessName: user.businessName }),
      ...(user.businessType && { businessType: user.businessType }),
      createdAt: admin.firestore.Timestamp.now(),
      updatedAt: admin.firestore.Timestamp.now()
    };

    const docRef = db.collection('users').doc();
    await docRef.set(userData);
    userIds[user.email] = docRef.id;
    
    // Highlight admin user creation
    if (user.role === 'admin') {
      console.log(`  🔑 ADMIN CREATED: ${user.email} (password: ${user.password})`);
    } else {
      console.log(`  ✓ Created user: ${user.email}`);
    }
  }
  
  console.log(`✅ ${seedData.users.length} users created`);
  return userIds;
}

async function seedBusinesses(userIds) {
  console.log('🏢 Seeding businesses...');
  const businessMap = {};
  
  for (const biz of seedData.businesses) {
    const businessData = {
      name: biz.name,
      type: biz.type,
      description: biz.description,
      location: biz.location,
      municipality: biz.municipality,
      contact: biz.contact,
      ...(biz.email && { email: biz.email }),
      ...(biz.website && { website: biz.website }),
      averageRating: biz.averageRating,
      totalReviews: biz.totalReviews,
      verified: biz.verified,
      image: biz.image,
      ...(biz.ownerEmail && { owner: userIds[biz.ownerEmail] }),
      createdAt: admin.firestore.Timestamp.now(),
      updatedAt: admin.firestore.Timestamp.now()
    };

    const docRef = db.collection('businesses').doc();
    await docRef.set(businessData);
    businessMap[biz.name] = docRef.id;
    console.log(`  ✓ Created business: ${biz.name}`);
  }
  
  console.log(`✅ ${seedData.businesses.length} businesses created`);
  return businessMap;
}

async function seedReviews(userIds, businessMap) {
  console.log('⭐ Seeding reviews...');
  let count = 0;
  
  for (const rev of seedData.reviews) {
    const businessId = businessMap[rev.business];
    const authorId = userIds[rev.author];
    
    const reviewData = {
      business: businessId,
      author: authorId,
      rating: rev.rating,
      title: rev.title,
      content: rev.content,
      sentiment: rev.sentiment,
      sentimentScore: rev.sentimentScore,
      categories: ['service', 'quality', 'value'],
      helpful: Math.floor(Math.random() * 10),
      unhelpful: Math.floor(Math.random() * 3),
      verified: true,
      status: 'approved',
      images: [],
      createdAt: admin.firestore.Timestamp.now(),
      updatedAt: admin.firestore.Timestamp.now()
    };

    const docRef = db.collection('reviews').doc();
    await docRef.set(reviewData);
    count++;
  }
  
  console.log(`✅ ${count} reviews created`);
}

async function seedRatings(businessMap) {
  console.log('📊 Seeding ratings...');
  
  for (const [bizName, bizId] of Object.entries(businessMap)) {
    const bizData = seedData.businesses.find(b => b.name === bizName);
    
    const ratingData = {
      business: bizId,
      avgRating: bizData.averageRating,
      count1Star: Math.floor(bizData.totalReviews * 0.05),
      count2Star: Math.floor(bizData.totalReviews * 0.05),
      count3Star: Math.floor(bizData.totalReviews * 0.20),
      count4Star: Math.floor(bizData.totalReviews * 0.30),
      count5Star: Math.floor(bizData.totalReviews * 0.40),
      updatedAt: admin.firestore.Timestamp.now()
    };

    const docRef = db.collection('ratings').doc();
    await docRef.set(ratingData);
  }
  
  console.log(`✅ ${Object.keys(businessMap).length} rating records created`);
}

async function seedInsights(businessMap) {
  console.log('🔍 Seeding insights...');
  
  for (const [bizName, bizId] of Object.entries(businessMap)) {
    const bizData = seedData.businesses.find(b => b.name === bizName);
    
    const insightData = {
      business: bizId,
      analysisDate: admin.firestore.Timestamp.now(),
      totalReviews: bizData.totalReviews,
      averageRating: bizData.averageRating,
      sentimentDistribution: {
        positive: Math.floor(bizData.totalReviews * 0.70),
        neutral: Math.floor(bizData.totalReviews * 0.15),
        negative: Math.floor(bizData.totalReviews * 0.15)
      },
      commonThemes: ['service quality', 'food', 'location', 'value for money'],
      recommendationScore: bizData.averageRating * 0.95,
      keyInsights: [
        `Customers love the ${bizData.type.toLowerCase()}`,
        'Service quality is consistently praised',
        'Great location for ' + bizData.municipality
      ],
      suggestedImprovements: ['Improve waiting times', 'Add more menu options'],
      createdAt: admin.firestore.Timestamp.now(),
      updatedAt: admin.firestore.Timestamp.now()
    };

    const docRef = db.collection('insights').doc();
    await docRef.set(insightData);
  }
  
  console.log(`✅ ${Object.keys(businessMap).length} insight records created`);
}

// ==========================================
// MAIN SEED FUNCTION
// ==========================================

async function runSeed() {
  try {
    console.log('\n🌱 Starting Insight Engine Firestore Seed...\n');
    
    // Seed in order
    await seedCategories();
    const userIds = await seedUsers();
    const businessMap = await seedBusinesses(userIds);
    await seedReviews(userIds, businessMap);
    await seedRatings(businessMap);
    await seedInsights(businessMap);

    console.log('\n✅ SEED COMPLETE!\n');
    console.log('📊 Data Summary:');
    console.log(`   • ${seedData.categories.length} categories`);
    console.log(`   • ${seedData.users.length} users`);
    console.log(`   • ${seedData.businesses.length} businesses`);
    console.log(`   • ${seedData.reviews.length} reviews`);
    console.log(`   • ${seedData.businesses.length} rating records`);
    console.log(`   • ${seedData.businesses.length} insight records`);
    console.log('\n🎯 Test Logins:');
    console.log('   Consumer: juan@example.com / password123');
    console.log('   Business Owner: ana@example.com / password123');
    console.log('   LGU Officer: bob@example.com / password123');
    console.log('\n🔥 Check your Firestore Database now!\n');

    process.exit(0);
  } catch (error) {
    console.error('❌ Seed error:', error);
    process.exit(1);
  }
}

// Run seed
runSeed();
