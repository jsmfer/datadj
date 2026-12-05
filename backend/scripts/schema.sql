CREATE TABLE bookmarks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    registration_id INTEGER NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (registration_id) REFERENCES registrations(id) ON DELETE CASCADE,
    UNIQUE(user_id, registration_id)
);
CREATE TABLE legal_consultations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('infringement', 'contract', 'registration', 'other')),
    question TEXT NOT NULL,
    contact VARCHAR(100),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'resolved')),
    answer TEXT,
    answered_by INTEGER,
    answered_at DATETIME,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (answered_by) REFERENCES users(id)
);
CREATE TABLE news (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    summary TEXT,
    cover_image VARCHAR(255),
    author_id INTEGER,
    author_name VARCHAR(100),
    category VARCHAR(50),
    is_published INTEGER DEFAULT 0,
    published_at DATETIME,
    view_count INTEGER DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id) REFERENCES users(id)
);
CREATE TABLE objections (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    registration_id INTEGER NOT NULL,
    objector_name VARCHAR(100) NOT NULL,
    objector_contact VARCHAR(100) NOT NULL,
    objection_type VARCHAR(50) NOT NULL CHECK (objection_type IN ('ownership', 'accuracy', 'duplicate', 'other')),
    reason TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'resolved', 'rejected')),
    handler_comment TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    resolved_at DATETIME,
    FOREIGN KEY (registration_id) REFERENCES registrations(id)
);
CREATE TABLE operation_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER,
    username VARCHAR(100),
    action VARCHAR(100) NOT NULL,
    module VARCHAR(50),
    description TEXT,
    ip_address VARCHAR(50),
    user_agent TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
CREATE TABLE protection_cases (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    case_no VARCHAR(50) UNIQUE NOT NULL,
    title VARCHAR(200),
    applicant_id INTEGER NOT NULL,
    applicant_name VARCHAR(100) NOT NULL,
    applicant_phone VARCHAR(20) NOT NULL,
    registration_id INTEGER,
    registration_title VARCHAR(200),
    infringement_type VARCHAR(50) NOT NULL CHECK (infringement_type IN ('unauthorized-use', 'data-theft', 'copyright-infringement', 'breach-contract', 'other', 'copyright', 'trademark', 'trade_secret', 'trade-secret', 'data_breach', 'data-breach', 'unauthorized_use', 'unauthorized-use', 'patent')),
    description TEXT NOT NULL,
    infringer_info TEXT,
    expected_solution TEXT,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'investigating', 'resolved', 'closed', 'rejected')),
    handler_id INTEGER,
    handler_name VARCHAR(100),
    handle_comment TEXT,
    progress INTEGER DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    resolved_at DATETIME,
    FOREIGN KEY (applicant_id) REFERENCES users(id),
    FOREIGN KEY (registration_id) REFERENCES registrations(id),
    FOREIGN KEY (handler_id) REFERENCES users(id)
);
CREATE TABLE protection_evidence (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    case_id INTEGER NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_size INTEGER,
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (case_id) REFERENCES protection_cases(id) ON DELETE CASCADE
);
CREATE TABLE registration_files (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    registration_id INTEGER NOT NULL,
    file_type VARCHAR(20) NOT NULL CHECK (file_type IN ('sample', 'ownership', 'additional', 'other')),
    file_name VARCHAR(255) NOT NULL,
    original_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_url VARCHAR(500) NOT NULL,
    file_size INTEGER,
    mime_type VARCHAR(100),
    uploaded_by INTEGER,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (registration_id) REFERENCES registrations(id) ON DELETE CASCADE,
    FOREIGN KEY (uploaded_by) REFERENCES users(id)
);
CREATE TABLE registrations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    registration_no VARCHAR(50) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    category VARCHAR(50) NOT NULL CHECK (category IN ('financial', 'medical', 'traffic', 'education', 'industrial', 'other')),
    data_type VARCHAR(50) NOT NULL CHECK (data_type IN ('structured', 'unstructured', 'semi-structured', 'real-time')),
    data_size VARCHAR(20) CHECK (data_size IN ('small', 'medium', 'large', 'extra-large')),
    data_source TEXT,
    application_scene TEXT,
    update_frequency VARCHAR(20) CHECK (update_frequency IN ('real-time', 'daily', 'weekly', 'monthly', 'quarterly', 'yearly', 'static')),
    data_format VARCHAR(50),
    expected_value TEXT,
    description TEXT,
    holder_id INTEGER NOT NULL,
    holder_name VARCHAR(100) NOT NULL,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'reviewing', 'approved', 'rejected', 'revoked')),
    review_comment TEXT,
    reviewed_by INTEGER,
    reviewed_at DATETIME,
    published_at DATETIME,
    expires_at DATETIME,
    view_count INTEGER DEFAULT 0,
    bookmark_count INTEGER DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (holder_id) REFERENCES users(id),
    FOREIGN KEY (reviewed_by) REFERENCES users(id)
);
CREATE TABLE success_cases (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    case_type VARCHAR(50),
    result VARCHAR(100),
    amount DECIMAL(15,2),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_published INTEGER DEFAULT 1
);
CREATE TABLE system_config (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    config_key VARCHAR(100) UNIQUE NOT NULL,
    config_value TEXT,
    description TEXT,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(50) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'data_holder' CHECK (role IN ('data_holder', 'data_user', 'regulator', 'admin')),
    avatar VARCHAR(255),
    real_name VARCHAR(50),
    id_card VARCHAR(18),
    organization VARCHAR(100),
    org_code VARCHAR(50),
    verified INTEGER DEFAULT 0,
    verified_at DATETIME,
    status INTEGER DEFAULT 1 CHECK (status IN (0, 1)),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE verification_applications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('personal', 'enterprise')),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    real_name VARCHAR(50),
    id_card VARCHAR(18),
    id_card_front VARCHAR(255),
    id_card_back VARCHAR(255),
    enterprise_name VARCHAR(100),
    credit_code VARCHAR(50),
    business_license VARCHAR(255),
    authorization_letter VARCHAR(255),
    legal_person_name VARCHAR(50),
    legal_person_id_card VARCHAR(18),
    review_comment TEXT,
    reviewed_by INTEGER,
    reviewed_at DATETIME,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (reviewed_by) REFERENCES users(id)
);
CREATE INDEX idx_bookmarks_user ON bookmarks(user_id);
CREATE INDEX idx_news_published ON news(is_published, published_at);
CREATE INDEX idx_operation_logs_action ON operation_logs(action, created_at);
CREATE INDEX idx_operation_logs_user ON operation_logs(user_id, created_at);
CREATE INDEX idx_protection_cases_applicant ON protection_cases(applicant_id);
CREATE INDEX idx_protection_cases_status ON protection_cases(status);
CREATE INDEX idx_registrations_category ON registrations(category);
CREATE INDEX idx_registrations_created ON registrations(created_at);
CREATE INDEX idx_registrations_created_status ON registrations(created_at, status);
CREATE INDEX idx_registrations_holder ON registrations(holder_id);
CREATE INDEX idx_registrations_holder_status ON registrations(holder_id, status);
CREATE INDEX idx_registrations_status ON registrations(status);
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_verification_user ON verification_applications(user_id, status);
