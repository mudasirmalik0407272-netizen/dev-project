-- ============================================
-- Ravi Developers - Complete Database Schema
-- Combines: schema.sql + cms_schema.sql + phase3_migrations.sql
-- Total: 16 tables + indexes + default data
-- ============================================

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================
-- DROP ALL TABLES (in reverse dependency order)
-- ============================================
DROP TABLE IF EXISTS plots;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS inquiries;
DROP TABLE IF EXISTS testimonials;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS site_settings;
DROP TABLE IF EXISTS page_sections;
DROP TABLE IF EXISTS theme_settings;
DROP TABLE IF EXISTS navigation;
DROP TABLE IF EXISTS seo_settings;
DROP TABLE IF EXISTS email_campaigns;
DROP TABLE IF EXISTS sms_campaigns;
DROP TABLE IF EXISTS promotions;
DROP TABLE IF EXISTS system_backups;
DROP TABLE IF EXISTS email_templates;
DROP TABLE IF EXISTS advanced_settings;
DROP TABLE IF EXISTS notifications;

-- ============================================
-- CORE TABLES (from schema.sql)
-- ============================================

-- Users table (for admin login)
CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'admin',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Projects table
CREATE TABLE IF NOT EXISTS projects (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    location VARCHAR(255),
    total_area VARCHAR(100),
    status VARCHAR(50) DEFAULT 'Active',
    images JSON,
    features JSON,
    launch_date DATE,
    completion_date DATE,
    starting_price DECIMAL(15,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Plots table
CREATE TABLE IF NOT EXISTS plots (
    id VARCHAR(36) PRIMARY KEY,
    project_id VARCHAR(36) NOT NULL,
    plot_number VARCHAR(50) NOT NULL,
    size VARCHAR(50),
    type VARCHAR(50),
    price DECIMAL(15,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'Available',
    area VARCHAR(50),
    facing VARCHAR(50),
    category VARCHAR(50),
    is_corner BOOLEAN DEFAULT FALSE,
    map_block VARCHAR(50),
    map_row INT,
    map_col INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
);

-- Inquiries table
CREATE TABLE IF NOT EXISTS inquiries (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    message TEXT,
    project_id VARCHAR(36),
    plot_id VARCHAR(36),
    status VARCHAR(50) DEFAULT 'New',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE SET NULL,
    FOREIGN KEY (plot_id) REFERENCES plots(id) ON DELETE SET NULL
);

-- Testimonials table
CREATE TABLE IF NOT EXISTS testimonials (
    id VARCHAR(36) PRIMARY KEY,
    customer_name VARCHAR(255) NOT NULL,
    customer_image VARCHAR(500),
    testimonial TEXT NOT NULL,
    rating INT DEFAULT 5,
    project_id VARCHAR(36),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE SET NULL
);

-- Site Settings table
CREATE TABLE IF NOT EXISTS site_settings (
    id VARCHAR(36) PRIMARY KEY,
    setting_key VARCHAR(255) UNIQUE NOT NULL,
    value TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================
-- CMS TABLES (from cms_schema.sql)
-- ============================================

-- Page sections management (for all dynamic content)
CREATE TABLE IF NOT EXISTS page_sections (
  id VARCHAR(36) PRIMARY KEY,
  page VARCHAR(50) NOT NULL,
  section_key VARCHAR(100) NOT NULL,
  title VARCHAR(255),
  subtitle VARCHAR(500),
  content JSON,
  images JSON,
  buttons JSON,
  display_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY unique_page_section (page, section_key)
);

-- Theme settings (full color customization)
CREATE TABLE IF NOT EXISTS theme_settings (
  id INT PRIMARY KEY AUTO_INCREMENT,
  -- Primary Colors
  primary_color VARCHAR(20) DEFAULT '#dc2626',
  primary_hover VARCHAR(20) DEFAULT '#b91c1c',
  primary_light VARCHAR(20) DEFAULT '#fef2f2',
  -- Secondary Colors
  secondary_color VARCHAR(20) DEFAULT '#111827',
  secondary_hover VARCHAR(20) DEFAULT '#1f2937',
  -- Background Colors
  background_main VARCHAR(20) DEFAULT '#ffffff',
  background_alt VARCHAR(20) DEFAULT '#f9fafb',
  background_dark VARCHAR(20) DEFAULT '#111827',
  -- Text Colors
  text_primary VARCHAR(20) DEFAULT '#111827',
  text_secondary VARCHAR(20) DEFAULT '#6b7280',
  text_light VARCHAR(20) DEFAULT '#9ca3af',
  text_white VARCHAR(20) DEFAULT '#ffffff',
  -- Border Colors
  border_light VARCHAR(20) DEFAULT '#e5e7eb',
  border_medium VARCHAR(20) DEFAULT '#d1d5db',
  -- Accent Colors
  accent_success VARCHAR(20) DEFAULT '#22c55e',
  accent_warning VARCHAR(20) DEFAULT '#f59e0b',
  accent_error VARCHAR(20) DEFAULT '#ef4444',
  -- Typography
  font_family VARCHAR(50) DEFAULT 'Inter',
  font_heading VARCHAR(50) DEFAULT 'Inter',
  -- Assets
  logo_url VARCHAR(500),
  logo_dark_url VARCHAR(500),
  favicon_url VARCHAR(500),
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Navigation/menu management
CREATE TABLE IF NOT EXISTS navigation (
  id VARCHAR(36) PRIMARY KEY,
  label VARCHAR(100) NOT NULL,
  href VARCHAR(200) NOT NULL,
  parent_id VARCHAR(36) NULL,
  display_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  is_external BOOLEAN DEFAULT false,
  icon VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (parent_id) REFERENCES navigation(id) ON DELETE CASCADE
);

-- SEO settings per page
CREATE TABLE IF NOT EXISTS seo_settings (
  id VARCHAR(36) PRIMARY KEY,
  page VARCHAR(50) NOT NULL UNIQUE,
  meta_title VARCHAR(100),
  meta_description VARCHAR(500),
  meta_keywords VARCHAR(500),
  og_title VARCHAR(100),
  og_description VARCHAR(500),
  og_image VARCHAR(500),
  canonical_url VARCHAR(500),
  robots_meta VARCHAR(50) DEFAULT 'index, follow',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================
-- PHASE 3 TABLES (from phase3_migrations.sql)
-- ============================================

-- Email Campaigns Table
CREATE TABLE IF NOT EXISTS email_campaigns (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  subject VARCHAR(255) NOT NULL,
  content TEXT,
  recipient_type ENUM('all', 'customers', 'inquiries') DEFAULT 'all',
  recipient_count INT DEFAULT 0,
  sent_count INT DEFAULT 0,
  status ENUM('draft', 'scheduled', 'sent', 'failed') DEFAULT 'draft',
  scheduled_at TIMESTAMP NULL,
  sent_at TIMESTAMP NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- SMS Campaigns Table
CREATE TABLE IF NOT EXISTS sms_campaigns (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  recipient_type ENUM('all', 'customers', 'inquiries') DEFAULT 'all',
  recipient_count INT DEFAULT 0,
  sent_count INT DEFAULT 0,
  status ENUM('draft', 'sent', 'failed') DEFAULT 'draft',
  sent_at TIMESTAMP NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Promotions/Offers Table
CREATE TABLE IF NOT EXISTS promotions (
  id VARCHAR(36) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  description TEXT,
  code VARCHAR(50) UNIQUE NOT NULL,
  discount_type ENUM('percentage', 'fixed') DEFAULT 'percentage',
  discount_value DECIMAL(10, 2) NOT NULL,
  min_booking_amount DECIMAL(15, 2) DEFAULT 0,
  valid_from DATE,
  valid_until DATE,
  max_uses INT NULL,
  used_count INT DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- System Backups Table
CREATE TABLE IF NOT EXISTS system_backups (
  id VARCHAR(36) PRIMARY KEY,
  filename VARCHAR(255) NOT NULL,
  size BIGINT DEFAULT 0,
  status ENUM('pending', 'completed', 'failed') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Email Templates Table
CREATE TABLE IF NOT EXISTS email_templates (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(100) UNIQUE NOT NULL,
  subject VARCHAR(255) NOT NULL,
  body TEXT NOT NULL,
  variables JSON,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Advanced Settings Table
CREATE TABLE IF NOT EXISTS advanced_settings (
  id VARCHAR(36) PRIMARY KEY,
  setting_key VARCHAR(100) UNIQUE NOT NULL,
  setting_value TEXT,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Notifications Table
CREATE TABLE IF NOT EXISTS notifications (
  id VARCHAR(36) PRIMARY KEY,
  user_id VARCHAR(36) NULL,
  type VARCHAR(50) NOT NULL,
  title VARCHAR(255) NOT NULL,
  message TEXT,
  entity_type VARCHAR(50),
  entity_id VARCHAR(36),
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================
-- INDEXES
-- ============================================

CREATE INDEX idx_email_campaigns_status ON email_campaigns(status);
CREATE INDEX idx_sms_campaigns_status ON sms_campaigns(status);
CREATE INDEX idx_promotions_active ON promotions(is_active);
CREATE INDEX idx_promotions_code ON promotions(code);
CREATE INDEX idx_backups_status ON system_backups(status);
CREATE INDEX idx_advanced_settings_key ON advanced_settings(setting_key);
CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_read ON notifications(is_read);

-- ============================================
-- DEFAULT DATA
-- ============================================

-- Insert default admin user (password: admin123)
INSERT INTO users (id, email, password, name, role) VALUES
('550e8400-e29b-41d4-a716-446655440000', 'admin@ravi.com', '$2a$12$7YcccriKTGA/gyWBAu/JeuynQAJ5v93jOBNYJ1wCKeZeCvqWwGNgq', 'Admin User', 'admin');

-- Insert default site settings
INSERT INTO site_settings (id, setting_key, value) VALUES
('660e8400-e29b-41d4-a716-446655440001', 'siteName', 'Ravi Developers'),
('660e8400-e29b-41d4-a716-446655440002', 'siteDescription', 'Premium Real Estate Solutions'),
('660e8400-e29b-41d4-a716-446655440003', 'contactEmail', 'contact@ravi.com'),
('660e8400-e29b-41d4-a716-446655440004', 'contactPhone', '+92-XXX-XXXXXXX'),
('660e8400-e29b-41d4-a716-446655440005', 'whatsappNumber', '+92-XXX-XXXXXXX');

-- Insert default theme settings
INSERT INTO theme_settings (id) VALUES (1);

-- Insert default navigation
INSERT INTO navigation (id, label, href, display_order, is_active) VALUES
('nav-001', 'Home', '/', 1, true),
('nav-002', 'Projects', '/projects', 2, true),
('nav-003', 'Plots', '/plots', 3, true),
('nav-004', 'About', '/about', 4, true),
('nav-005', 'Gallery', '/gallery', 5, true),
('nav-006', 'Contact', '/contact', 6, true);

-- Insert default SEO settings
INSERT INTO seo_settings (id, page, meta_title, meta_description, meta_keywords) VALUES
('seo-001', 'home', 'Ravi Developers - Premium Real Estate in Rahim Yar Khan', 'Premium housing societies and plots in Rahim Yar Khan. Punjnad Housing Society, Ravi Garden, and more.', 'ravi developers, rahim yar khan, housing society, plots, real estate'),
('seo-002', 'about', 'About Ravi Developers - Building Trust Since 2005', 'Learn about Ravi Developers journey, mission, and vision. Leading real estate developer in Rahim Yar Khan.', 'about ravi developers, real estate company, rahim yar khan'),
('seo-003', 'projects', 'Our Projects - Ravi Developers', 'Explore our premium housing societies and commercial projects in Rahim Yar Khan.', 'projects, housing societies, punjnad, ravi garden'),
('seo-004', 'plots', 'Available Plots - Ravi Developers', 'Find your perfect plot in our premium housing societies. 3 Marla to 8 Kanal plots available.', 'plots for sale, 3 marla, 5 marla, 10 marla, 1 kanal'),
('seo-005', 'contact', 'Contact Us - Ravi Developers', 'Get in touch with Ravi Developers. Visit our office or contact us for plot bookings and inquiries.', 'contact ravi developers, plot booking, office location'),
('seo-006', 'gallery', 'Project Gallery - Ravi Developers', 'View images of our completed and ongoing projects. Visual tour of Punjnad Housing Society and more.', 'gallery, project images, housing society photos');

-- Insert default page sections for HOME page
INSERT INTO page_sections (id, page, section_key, title, subtitle, content, images, buttons, display_order, is_active) VALUES
('sec-home-001', 'home', 'hero', 'Premium Living in Rahim Yar Khan', 'Experience luxury living with modern amenities', 
 '{"badge": "Punjab\'s Most Trusted Developer", "starting_price": "Starting from PKR 1.5 Million"}',
 '["hero-main.jpg"]',
 '[{"text": "View Projects", "link": "/projects", "variant": "primary"}, {"text": "Contact Us", "link": "/contact", "variant": "secondary"}]',
 1, true),
('sec-home-002', 'home', 'stats', 'Our Impact', '',
 '{"items": [{"label": "Active Projects", "value": "5", "icon": "building"}, {"label": "Available Plots", "value": "1200+", "icon": "home"}, {"label": "Sqft Developed", "value": "10M+", "icon": "trending"}, {"label": "Happy Families", "value": "1000+", "icon": "check"}]}',
 '[]', '[]', 2, true),
('sec-home-003', 'home', 'featured_projects', 'Featured Projects', 'Discover our premium housing societies',
 '{"description": "Explore our carefully designed communities that offer modern amenities, prime locations, and excellent investment opportunities."}',
 '[]', '[{"text": "View All Projects", "link": "/projects", "variant": "outline"}]', 3, true),
('sec-home-004', 'home', 'why_choose', 'Why Choose Ravi Developers?', '',
 '{"features": [{"title": "Prime Locations", "desc": "All projects located in developing areas with high growth potential"}, {"title": "Modern Infrastructure", "desc": "Wide roads, parks, schools, and all modern amenities"}, {"title": "Legal Security", "desc": "All projects are LDA approved with clear documentation"}, {"title": "Flexible Payments", "desc": "Easy installment plans to make your dream home affordable"}]}',
 '[]', '[]', 4, true),
('sec-home-005', 'home', 'testimonials', 'What Our Customers Say', 'Trusted by thousands of families',
 '{}', '[]', '[]', 5, true),
('sec-home-006', 'home', 'cta', 'Ready to Find Your Perfect Plot?', 'Book a site visit or contact our sales team',
 '{"description": "Our team is ready to help you find the perfect plot for your dream home or investment. Schedule a free site visit today."}',
 '[]', '[{"text": "Schedule Visit", "link": "/contact", "variant": "primary"}, {"text": "Call Now", "link": "tel:+923001234567", "variant": "secondary"}]', 6, true);

-- Insert default page sections for ABOUT page
INSERT INTO page_sections (id, page, section_key, title, subtitle, images, content, display_order, is_active) VALUES
('sec-about-001', 'about', 'hero', 'About Ravi Developers', 'Building trust, communities, and dreams in Rahim Yar Khan',
 '["about-hero.jpg"]', '{}', 1, true),
('sec-about-002', 'about', 'story', 'Our Story', '',
 '["story-1.jpg", "story-2.jpg"]', '{"paragraphs": ["Founded in 2005, Ravi Developers has grown from a small property developer to one of the most trusted names in Rahim Yar Khan real estate. Our journey began with a simple mission: to provide quality housing at affordable prices.", "Over the years, we have developed multiple successful housing societies including Punjnad Housing Society, Ravi Garden, and Punjnad Commercial Center. Each project reflects our commitment to quality and customer satisfaction."]}', 2, true),
('sec-about-003', 'about', 'mission_vision', 'Mission & Vision', '',
 '[]', '{"mission": "To provide affordable, quality housing solutions while maintaining the highest standards of integrity and customer service.", "vision": "To become the most trusted real estate developer in Punjab, known for innovative communities and sustainable development."}', 3, true),
('sec-about-004', 'about', 'values', 'Our Core Values', '',
 '[]', '{"values": [{"title": "Integrity", "desc": "We believe in transparent dealings and honest communication"}, {"title": "Quality", "desc": "No compromise on construction standards and materials"}, {"title": "Innovation", "desc": "Modern designs with sustainable practices"}, {"title": "Customer First", "desc": "Your satisfaction is our ultimate goal"}]}', 4, true);

-- Insert default page sections for CONTACT page
INSERT INTO page_sections (id, page, section_key, title, subtitle, content, images, display_order, is_active) VALUES
('sec-contact-001', 'contact', 'hero', 'Contact Us', 'Get in touch with our team for inquiries and site visits',
 '{}', '["contact-hero.jpg"]', 1, true),
('sec-contact-002', 'contact', 'form', 'Send Us a Message', 'Fill out the form and we will get back to you within 24 hours',
 '{"fields": [{"name": "name", "label": "Full Name", "type": "text", "required": true}, {"name": "email", "label": "Email Address", "type": "email", "required": true}, {"name": "phone", "label": "Phone Number", "type": "tel", "required": true}, {"name": "message", "label": "Message", "type": "textarea", "required": true}]}',
 '[]', 2, true),
('sec-contact-003', 'contact', 'info', 'Visit Our Office', '',
 '{"info_cards": [{"title": "Head Office", "address": "Main Boulevard, Punjnad Housing Society, Rahim Yar Khan", "phone": "+92-300-1234567", "email": "info@ravidevelopers.com", "hours": "Mon-Sat: 9AM - 6PM"}, {"title": "Site Office", "address": "Ravi Garden, Sadiq Road, Rahim Yar Khan", "phone": "+92-300-7654321", "email": "sales@ravidevelopers.com", "hours": "Mon-Sun: 10AM - 8PM"}]}',
 '[]', 3, true);

-- Insert default page sections for GALLERY page
INSERT INTO page_sections (id, page, section_key, title, subtitle, content, images, display_order, is_active) VALUES
('sec-gallery-001', 'gallery', 'hero', 'Project Gallery', 'Explore our completed and ongoing projects',
 '{}', '["gallery-hero.jpg"]', 1, true),
('sec-gallery-002', 'gallery', 'filters', '', '',
 '{"categories": ["All", "Punjnad Housing", "Ravi Garden", "Commercial Center", "Infrastructure", "Amenities"]}',
 '[]', 2, true);

-- Insert default email templates
INSERT INTO email_templates (id, name, subject, body, variables) VALUES
('welcome_template', 'welcome', 'Welcome to Ravi Developers!', 
 '<h1>Welcome {{name}}!</h1><p>Thank you for your interest in Ravi Developers. We will contact you shortly.</p>',
 '["name"]'),
('inquiry_confirmation', 'inquiry_confirmation', 'We Received Your Inquiry',
 '<h1>Thank you {{name}}</h1><p>We have received your inquiry and will get back to you within 24 hours.</p>',
 '["name"]'),
('booking_confirmation', 'booking_confirmation', 'Your Booking is Confirmed',
 '<h1>Booking Confirmed</h1><p>Dear {{name}}, your booking for plot {{plotNumber}} has been confirmed.</p>',
 '["name", "plotNumber"]'),
('payment_receipt', 'payment_receipt', 'Payment Received',
 '<h1>Payment Receipt</h1><p>We received your payment of {{amount}} for booking {{bookingId}}.</p>',
 '["amount", "bookingId"]');

-- Insert default advanced settings
INSERT INTO advanced_settings (id, setting_key, setting_value) VALUES
('lang_default', 'default_language', '"en"'),
('lang_urdu', 'urdu_enabled', 'false'),
('lang_rtl', 'rtl_enabled', 'false'),
('cache_enabled', 'cache_enabled', 'true'),
('cache_duration', 'cache_duration', '3600'),
('maintenance_mode', 'maintenance_mode', 'false'),
('analytics_enabled', 'analytics_enabled', 'false');

SET FOREIGN_KEY_CHECKS = 1;
