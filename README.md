# PriceNova – AI Pricing Intelligence
**Smarter Pricing. Better Decisions.**

A full-stack AI-powered pricing intelligence platform combining **E-commerce Product Price Comparison**, **AI-Based Product Price Prediction**, and **Dynamic Pricing Recommendations**.

## Architecture
- **Frontend**: React.js, Tailwind CSS, Chart.js (`frontend/`)
- **Backend**: Java 17+, Spring Boot, Spring Security, Spring Data JPA, REST APIs (`backend/`)
- **Database**: MySQL 8+ with 15 core tables (`database/schema.sql`)
- **AI/ML Microservice**: Python Flask, Pandas, NumPy, Scikit-learn, Matplotlib, Joblib (`ml-service/`)

## Quick Start
1. **MySQL Database**:
   ```sql
   CREATE DATABASE pr Nova_db; -- or use database/schema.sql
   ```
   Run `mysql -u root -p < database/schema.sql`
2. **Python ML Service**:
   ```bash
   cd ml-service
   pip install -r requirements.txt
   python train.py
   python app.py
   ```
3. **Spring Boot Backend**:
   ```bash
   cd backend
   mvn spring-boot:run
   ```
4. **React Frontend**:
   Open `frontend/index.html` (or run `npm install && npm run dev` if using Vite).

> **Disclaimer**: Predictions are statistical estimates based on historical/sample pricing data, not financial guarantees.
>
> ## Dashboard Preview
![PriceNova Dashboard Preview](screenshots/dashboard-preview.webp)
