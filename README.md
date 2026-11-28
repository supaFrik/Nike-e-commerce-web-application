<p align="center">
  <img src="src/main/resources/static/images/e0891c394d4f7b7c09e783e29df07505.png" alt="Nike Storefront" width="380" />
</p>

# Nike E-Commerce Web Application

[![Java 17](https://img.shields.io/badge/Java-17-orange?logo=openjdk&logoColor=white)](https://www.oracle.com/java/)
[![Spring Boot 3.2.12](https://img.shields.io/badge/Spring%20Boot-3.2.12-6DB33F?logo=springboot&logoColor=white)](https://spring.io/projects/spring-boot)
[![MySQL 8.0](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)](https://www.mysql.com/)
[![Flyway 11 Migrations](https://img.shields.io/badge/Flyway-V1..V11-CC0200?logo=flyway&logoColor=white)](https://flywaydb.org/)
[![Docker Ready](https://img.shields.io/badge/Docker-Ready-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)
[![GHCR Registry](https://img.shields.io/badge/GHCR-Automated_CI%2FCD-2088FF?logo=github-actions&logoColor=white)](https://github.com/supaFrik/Nike-e-commerce-web-application/pkgs/container/nike-e-commerce-web-application)
[![k6 Tested](https://img.shields.io/badge/k6-50k_SKU_Load_Tested-7D64FF?logo=k6&logoColor=white)](https://k6.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Production Live](https://img.shields.io/badge/Production-vietwear.pro.vn-000000?style=flat&logo=nike&logoColor=white)](https://www.vietwear.pro.vn/)

> **A production-grade, full-stack Spring Boot e-commerce platform** — featuring a pixel-calibrated Nike customer storefront, a robust **Admin Control Center**, Spring Security with JWT & Google OAuth2, VNPay payment gateway integration, database migrations (Flyway V1–V11), full containerization, and automated CI/CD deployment to [vietwear.pro.vn](https://www.vietwear.pro.vn/).

> **Brand Disclaimer:** Nike names, logos, and product designs belong to Nike, Inc. This project is created for architectural mastery, educational research, and technical portfolio demonstration. Replace all branded trademarks before any commercial utilization.

---

## Table of Contents
- [Project Overview](#project-overview)
- [Architecture & Design System](#architecture--design-system)
  - [System Flow](#system-flow)
  - [Customer Storefront](#customer-storefront-experience)
- [Technology Stack](#technology-stack)
- [Database Schema & Migrations](#database-schema--migrations)
- [Installation & Quickstart](#installation--quickstart)
  - [Prerequisites](#prerequisites)
  - [1. Running with Docker (Recommended)](#1-running-with-docker-recommended)
  - [2. Running Locally with Maven](#2-running-locally-with-maven)
- [Environment Configuration](#environment-configuration)
- [DevOps, CI/CD & Production Deployment](#devops-cicd--production-deployment)
- [Performance & Observability](#performance--observability)
- [Developer Onboarding & Contributing](#developer-onboarding--contributing)
- [License](#license)

---

## Project Overview

Nike E-Commerce is structured as a **Package-by-Feature Modular Monolith**. Instead of segmenting code by technical artifacts (all controllers together, all models together), every business domain owns its controllers, DTOs, entities, repositories, exceptions, and business rules:

```text
Discovery -> Variant Customization -> Bag -> Dynamic Checkout -> Order Placement -> VNPay Gateway -> Admin Telemetry & Fulfillment
```

### Core Architecture Highlights
- **Decoupled DTO Boundaries:** Zero JPA entity leakage across API or view boundaries; all views and endpoints interact strictly via immutable Java 17 records.
- **Data Integrity Invariants:** Strict relational constraints (`product.category_id NOT NULL`) paired with administrative reassignment sheets to eliminate orphan records.
- **Optimistic Concurrency:** Versioned inventory tracking (`@Version`) prevents overselling under high-throughput flash drops.
- **High-Performance Catalog:** Composite database indexing and lightweight constructor expressions (`SELECT new ProductListItemView(...)`) deliver sub-50ms catalog retrieval across 50,000+ SKUs.

---

## Architecture & Design System

### System Flow

```mermaid
flowchart LR
    User[Customer / Admin] --> Web[Spring MVC + JSP + Static Assets]
    Web --> Sec[Spring Security 6: Form / JWT / OAuth2]
    Sec --> Features[Package-by-Feature Services]
    Features --> Repos[Spring Data JPA Repositories]
    Repos --> DB[(MySQL 8.0 · Flyway V1..V11)]
    
    Features --> Ext[Third-Party Services]
    Ext --> VNPay[VNPay Sandbox]
    Ext --> Cloudinary[Cloudinary CDN]
    Ext --> Mail[SMTP Mailer]

    AppEngine[Actuator Metrics] -.-> Prom[Prometheus]
    Prom -.-> Graf[Grafana 3001]
```

### Customer Storefront Experience
- **Interactive Sticky Header:** Smooth auto-hide slide-up animation on scroll down; re-emerges gracefully on scroll up while preserving category filter bar stickiness.
- **Streamlined Bag & Checkout:** Calibrated to official Nike design standards — removed artificial progress bars and redundant National ID inputs; refined gap spacing, coupon discounts, and terms checkboxes.
- **Order Tracking & Detail:** Clean two-column layout with real-time status banners, recipient shipping summary, payment breakdown, and item cancellation workflows.
- **Payment Gateway:** Multi-option checkout supporting Cash-on-Delivery (COD) and automated **VNPay Sandbox** redirection with HMAC SHA512 signature validation.

---

## Technology Stack

| Domain | Technology | Key Details |
|---|---|---|
| **Core Runtime** | Java 17 (Eclipse Temurin) | Modern LTS features, Records, Pattern Matching |
| **Backend Framework** | Spring Boot 3.2.12 | Spring MVC, Spring Data JPA, Spring Security 6, Spring Actuator |
| **Database & ORM** | MySQL 8.0, Hibernate 6 | Flyway V1–V11 database migration engine, HikariCP |
| **Security & Auth** | Spring Security, Nimbus JWT, OAuth2 | Form login, Bearer tokens, Google OAuth2 login |
| **View & UI Layer** | Jakarta JSP 3.1, JSTL, Vanilla JS | CSS Design Tokens, Responsive Variables, SVG Charts |
| **Payment & Integrations** | VNPay Gateway, Cloudinary, SMTP | HMAC SHA512 hashing, Cloudinary CDN asset resolver |
| **Containerization** | Docker, Docker Compose | Multi-stage Dockerfile, local & production profiles |
| **CI/CD & Registry** | GitHub Actions, GHCR | Automated build, test, and image publishing to GHCR |
| **Monitoring & Testing** | Prometheus, Grafana, k6, Playwright | Actuator exporter, Grafana dashboards, E2E headless validation |

---

## Database Schema & Migrations

Database versioning is enforced via **Flyway**. All schema evolutions are immutable and tracked sequentially:

| Version | Migration Script | Description |
|---|---|---|
| `V1` | `V1__init_schema.sql` | Baseline schema: users, roles, products, colors, variants, images, orders, order items. |
| `V2` | `V2__reconcile_enum_columns_with_hibernate.sql` | Enum type synchronization with Hibernate 6 naming strategies. |
| `V3` | `V3__add_oauth_provider_accounts.sql` | Adds OAuth provider link tables for Google authentication. |
| `V4` | `V4__ensure_payment_transaction_enum_columns_are_varchar.sql` | Standardizes payment transaction enum fields as `VARCHAR`. |
| `V5` | `V5__ensure_payment_transaction_raw_payload_columns_are_longtext.sql` | Expands raw transaction payload storage to `LONGTEXT`. |
| `V6` | `V6__ensure_application_enum_columns_are_varchar.sql` | Enforces uniform `VARCHAR` mapping across application-level enums. |
| `V7` | `V7__add_index_products_category_create_date.sql` | Composite index `idx_products_cat_created` for high-speed catalog pagination. |
| `V8` | `V8__drop_inventory_status_from_product_variants.sql` | Normalizes inventory quantities into dynamic computed stock counts. |
| `V9` | `V9__create_coupons_table.sql` | Schema for coupon management, discount rules, and redemption limits. |
| `V10` | `V10__create_product_style_posts_table.sql` | Styling inspiration posts and customer looks linkage. |
| `V11` | `V11__admin_v2_hardening.sql` | Adds foreign key indices and performance tuning for Admin V2 APIs. |

---

## Installation & Quickstart

### Prerequisites
- **Java 17+** (`java -version`)
- **Maven 3.9+** (`mvn -version`)
- **Docker Desktop** (`docker --version`)
- **Git**

```bash
# Clone the repository
git clone https://github.com/supaFrik/Nike-e-commerce-web-application.git
cd "Nike Ecommerce Web Application"

# Configure environment variables
cp .env.example .env
```

### 1. Running with Docker (Recommended)

To run the complete production-like stack (App + MySQL):
```bash
# Start all services in the background
docker compose up -d --build

# Verify container status
docker compose ps
```
- **Storefront & Admin:** [http://localhost:8080](http://localhost:8080)
- **Default Admin Account:** `admin@nike.com` / `admin123`
- **Default Customer Account:** `customer@nike.com` / `customer123`

### 2. Running Locally with Maven

For local iterative development with hot-reloading:
```bash
# 1. Start only the MySQL database container
docker compose up -d mysql-db

# 2. Run the Spring Boot application on local profile (Port 9090)
mvn spring-boot:run -Dspring-boot.run.profiles=local
```
- **Local Application:** [http://localhost:9090](http://localhost:9090)

---

## Environment Configuration

Key configuration parameters (managed in `.env`):

| Variable | Description | Default / Example |
|---|---|---|
| `SPRING_PROFILES_ACTIVE` | Active Spring profile | `docker` / `local` / `prod` |
| `APP_PORT` | HTTP port for the application | `8080` (Docker) / `9090` (Local) |
| `MYSQL_URL` | JDBC database connection string | `jdbc:mysql://mysql-db:3306/nike_store?useSSL=false&...` |
| `MYSQL_USER` / `MYSQL_PASSWORD` | Database credentials | `nike_app` / `nike_secure_pass_2026` |
| `JWT_SECRET` | Base64-encoded signing key for tokens | Long random 256-bit string |
| `VNPAY_TMN_CODE` / `VNPAY_HASH_SECRET` | VNPay Sandbox merchant credentials | Provided in `.env.example` |
| `CLOUDINARY_URL` | Cloudinary asset hosting URL | `cloudinary://api_key:api_secret@cloud_name` |

---

## DevOps, CI/CD & Production Deployment

### Production Showcase
The application is continuously deployed to production at:
🌐 **[https://www.vietwear.pro.vn/](https://www.vietwear.pro.vn/)**

### Automated Pipeline (`.github/workflows/ci.yml`)
1. **Verification Stage (`build`):** Executes on every Push and Pull Request to `main`. Sets up Temurin JDK 17 and executes `mvn -B verify` (unit testing, integration testing, and Flyway migration verification).
2. **Containerization & Registry Stage (`docker`):** Automatically triggers on merged commits to `main`. Builds a multi-platform Docker image via `docker/setup-buildx-action` and pushes tagged images to **GitHub Container Registry (GHCR)**:
   - `ghcr.io/supafrik/nike-e-commerce-web-application:latest`
   - `ghcr.io/supafrik/nike-e-commerce-web-application:${{ github.sha }}`

```bash
# Pull the latest production image directly from GHCR
docker pull ghcr.io/supafrik/nike-e-commerce-web-application:latest
```

---

## Performance & Observability

### Load Testing with k6
Stress testing scenarios for 50,000+ SKU catalogs are located under `k6/`:
```bash
# Run smoke benchmark test
powershell -ExecutionPolicy Bypass -File k6/run-k6.ps1 -Type smoke

# Run 50k catalog load test
powershell -ExecutionPolicy Bypass -File k6/run-k6.ps1 -Type load
```

### Metrics & Monitoring
- **Spring Actuator Health:** [http://localhost:8080/actuator/health](http://localhost:8080/actuator/health)
- **Prometheus Metrics Endpoint:** [http://localhost:8080/actuator/prometheus](http://localhost:8080/actuator/prometheus)
- **Grafana Dashboard (Local monitoring stack):**
  ```bash
  docker compose -f docker/monitoring.yml up -d
  # Access dashboard at http://localhost:3001 (admin / admin)
  ```

---

## Developer Onboarding & Contributing

New to the project? Please consult our dedicated **[Developer Onboarding Guide (docs/ONBOARDING.md)](docs/ONBOARDING.md)**, which covers:
- Complete architectural layers & boundaries.
- 5-Day guided onboarding path for new contributors.
- Comprehensive file map and complexity hotspots.
- Guidelines for writing Flyway migrations and boundary DTOs.

### Contribution Rules
1. Work from feature branches (`git checkout -b feat/your-feature-name`).
2. Adhere to **Package-by-Feature** conventions.
3. Ensure all tests and compilation pass cleanly (`mvn clean verify`).
4. Write meaningful commit messages adhering to Conventional Commits.

---

## License

This project is licensed under the **[MIT License](LICENSE)**.

*Nike trademarks, brand identifiers, and product assets are the property of Nike, Inc.*
