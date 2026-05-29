const swaggerJsdoc = require('swagger-jsdoc');

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'Ecommerce API',
      version: '1.0.0',
      description: 'REST API for the Flutter Ecommerce app — admin panel backed by Express + MongoDB. All responses mirror the dummyjson.com shape so the Flutter client works with zero changes beyond the base URL.',
    },
    servers: [
      { url: 'https://ecommerce-flutter-riverprod.onrender.com', description: 'Production server' },
      { url: 'http://localhost:5000', description: 'Local development' },
    ],
    components: {
      securitySchemes: {
        bearerAuth: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' },
      },
      schemas: {
        Product: {
          type: 'object',
          properties: {
            id:                 { type: 'integer' },
            title:              { type: 'string' },
            description:        { type: 'string' },
            price:              { type: 'number' },
            discountPercentage: { type: 'number' },
            rating:             { type: 'number' },
            stock:              { type: 'integer' },
            brand:              { type: 'string' },
            category:           { type: 'string' },
            thumbnail:          { type: 'string' },
            images:             { type: 'array', items: { type: 'string' } },
          },
        },
        ProductInput: {
          type: 'object',
          required: ['title', 'description', 'price', 'stock', 'category'],
          properties: {
            title:              { type: 'string' },
            description:        { type: 'string' },
            price:              { type: 'number', minimum: 0 },
            discountPercentage: { type: 'number', minimum: 0, maximum: 100 },
            stock:              { type: 'integer', minimum: 0 },
            brand:              { type: 'string' },
            category:           { type: 'string' },
            thumbnail:          { type: 'string' },
            images:             { type: 'array', items: { type: 'string' } },
          },
        },
        User: {
          type: 'object',
          properties: {
            id:        { type: 'integer' },
            firstName: { type: 'string' },
            lastName:  { type: 'string' },
            email:     { type: 'string' },
            username:  { type: 'string' },
            role:      { type: 'string', enum: ['user', 'admin'] },
          },
        },
        AuthResponse: {
          allOf: [
            { $ref: '#/components/schemas/User' },
            {
              type: 'object',
              properties: {
                token:        { type: 'string' },
                refreshToken: { type: 'string' },
              },
            },
          ],
        },
        Order: {
          type: 'object',
          properties: {
            id:        { type: 'string' },
            userId:    { type: 'string' },
            items:     { type: 'array' },
            total:     { type: 'number' },
            status:    { type: 'string', enum: ['pending', 'processing', 'shipped', 'delivered', 'cancelled'] },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
        Category: {
          type: 'object',
          properties: {
            id:    { type: 'string' },
            name:  { type: 'string' },
            label: { type: 'string' },
            image: { type: 'string' },
          },
        },
        Error: {
          type: 'object',
          properties: { message: { type: 'string' } },
        },
      },
    },
    security: [{ bearerAuth: [] }],
  },
  apis: ['./src/routes/*.js'],
};

module.exports = swaggerJsdoc(options);
