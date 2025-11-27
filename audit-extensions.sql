-- 审核功能字段扩展 SQL
-- 为 treehole_posts 表添加审核相关字段

-- 检查表是否存在，如果存在则添加审核字段
DO $$
BEGIN
    -- 为 treehole_posts 表添加审核字段（如果表存在）
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'treehole_posts') THEN
        -- 添加审核状态字段
        IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                      WHERE table_name = 'treehole_posts' AND column_name = 'audit_status') THEN
            ALTER TABLE treehole_posts ADD COLUMN audit_status TEXT DEFAULT 'pending' 
            CHECK (audit_status IN ('pending', 'approved', 'rejected'));
        END IF;
        
        -- 添加审核时间字段
        IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                      WHERE table_name = 'treehole_posts' AND column_name = 'audit_time') THEN
            ALTER TABLE treehole_posts ADD COLUMN audit_time TIMESTAMPTZ;
        END IF;
        
        -- 添加审核人ID字段
        IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                      WHERE table_name = 'treehole_posts' AND column_name = 'auditor_id') THEN
            ALTER TABLE treehole_posts ADD COLUMN auditor_id UUID;
        END IF;
        
        -- 添加审核原因字段
        IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                      WHERE table_name = 'treehole_posts' AND column_name = 'audit_reason') THEN
            ALTER TABLE treehole_posts ADD COLUMN audit_reason TEXT;
        END IF;
        
        -- 创建审核状态索引
        CREATE INDEX IF NOT EXISTS idx_treehole_posts_audit_status ON treehole_posts(audit_status);
        CREATE INDEX IF NOT EXISTS idx_treehole_posts_audit_time ON treehole_posts(audit_time);
        
        RAISE NOTICE 'treehole_posts 表审核字段已添加';
    ELSE
        RAISE NOTICE 'treehole_posts 表不存在，跳过字段添加';
    END IF;
END $$;

-- 创建举报表（如果不存在）
CREATE TABLE IF NOT EXISTS reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reporter_id UUID REFERENCES users(id) ON DELETE SET NULL,
    target_id UUID NOT NULL,
    target_type TEXT NOT NULL DEFAULT 'post' CHECK (target_type IN ('post', 'comment', 'user')),
    report_reason TEXT NOT NULL,
    report_type TEXT NOT NULL DEFAULT 'inappropriate' CHECK (report_type IN ('inappropriate', 'spam', 'harassment', 'violence', 'copyright', 'other')),
    description TEXT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'reviewing', 'resolved', 'dismissed')),
    admin_notes TEXT,
    resolved_at TIMESTAMPTZ,
    resolved_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 为举报表添加注释
COMMENT ON TABLE reports IS '用户举报表';
COMMENT ON COLUMN reports.reporter_id IS '举报人ID';
COMMENT ON COLUMN reports.target_id IS '被举报对象ID';
COMMENT ON COLUMN reports.target_type IS '被举报对象类型：post-帖子, comment-评论, user-用户';
COMMENT ON COLUMN reports.report_reason IS '举报原因';
COMMENT ON COLUMN reports.report_type IS '举报类型';
COMMENT ON COLUMN reports.description IS '详细描述';
COMMENT ON COLUMN reports.status IS '处理状态：pending-待处理, reviewing-处理中, resolved-已解决, dismissed-已忽略';
COMMENT ON COLUMN reports.admin_notes IS '管理员备注';
COMMENT ON COLUMN reports.resolved_at IS '解决时间';
COMMENT ON COLUMN reports.resolved_by IS '处理人ID';

-- 创建举报表索引
CREATE INDEX IF NOT EXISTS idx_reports_target ON reports(target_id, target_type);
CREATE INDEX IF NOT EXISTS idx_reports_status ON reports(status);
CREATE INDEX IF NOT EXISTS idx_reports_created_at ON reports(created_at);
CREATE INDEX IF NOT EXISTS idx_reports_reporter_id ON reports(reporter_id);

-- 创建敏感词表
CREATE TABLE IF NOT EXISTS sensitive_words (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    word TEXT NOT NULL,
    word_type TEXT NOT NULL DEFAULT 'general' CHECK (word_type IN ('political', 'pornographic', 'abusive', 'violent', 'spam', 'general')),
    action_type TEXT NOT NULL DEFAULT 'block' CHECK (action_type IN ('block', 'replace', 'warn')),
    replacement_word TEXT,
    severity_level INTEGER DEFAULT 1 CHECK (severity_level BETWEEN 1 AND 5),
    is_active BOOLEAN DEFAULT TRUE,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 为敏感词表添加注释
COMMENT ON TABLE sensitive_words IS '敏感词管理表';
COMMENT ON COLUMN sensitive_words.word IS '敏感词内容';
COMMENT ON COLUMN sensitive_words.word_type IS '敏感词类型：political-政治, pornographic-色情, abusive-辱骂, violent-暴力, spam-垃圾信息, general-一般';
COMMENT ON COLUMN sensitive_words.action_type IS '处理方式：block-屏蔽, replace-替换, warn-警告';
COMMENT ON COLUMN sensitive_words.replacement_word IS '替换词（当action_type为replace时使用）';
COMMENT ON COLUMN sensitive_words.severity_level IS '严重级别：1-5，1最轻，5最严重';
COMMENT ON COLUMN sensitive_words.is_active IS '是否启用';
COMMENT ON COLUMN sensitive_words.created_by IS '创建人ID';

-- 创建敏感词表索引
CREATE INDEX IF NOT EXISTS idx_sensitive_words_word ON sensitive_words(word);
CREATE INDEX IF NOT EXISTS idx_sensitive_words_type ON sensitive_words(word_type);
CREATE INDEX IF NOT EXISTS idx_sensitive_words_active ON sensitive_words(is_active);

-- 创建审核记录表（用于记录详细的审核操作）
CREATE TABLE IF NOT EXISTS audit_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    target_id UUID NOT NULL,
    target_type TEXT NOT NULL DEFAULT 'post' CHECK (target_type IN ('post', 'comment', 'article', 'user')),
    action TEXT NOT NULL DEFAULT 'review' CHECK (action IN ('review', 'approve', 'reject', 'delete', 'edit')),
    old_status TEXT,
    new_status TEXT,
    reason TEXT,
    admin_id UUID REFERENCES users(id) ON DELETE SET NULL,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 为审核记录表添加注释
COMMENT ON TABLE audit_records IS '审核操作记录表';
COMMENT ON COLUMN audit_records.target_id IS '目标对象ID';
COMMENT ON COLUMN audit_records.target_type IS '目标类型：post-帖子, comment-评论, article-文章, user-用户';
COMMENT ON COLUMN audit_records.action IS '操作类型：review-审核, approve-通过, reject-拒绝, delete-删除, edit-编辑';
COMMENT ON COLUMN audit_records.old_status IS '修改前状态';
COMMENT ON COLUMN audit_records.new_status IS '修改后状态';
COMMENT ON COLUMN audit_records.reason IS '操作原因';
COMMENT ON COLUMN audit_records.admin_id IS '操作管理员ID';

-- 创建审核记录表索引
CREATE INDEX IF NOT EXISTS idx_audit_records_target ON audit_records(target_id, target_type);
CREATE INDEX IF NOT EXISTS idx_audit_records_admin_id ON audit_records(admin_id);
CREATE INDEX IF NOT EXISTS idx_audit_records_created_at ON audit_records(created_at);

-- 创建通知模板表
CREATE TABLE IF NOT EXISTS notification_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    template_type TEXT NOT NULL DEFAULT 'email' CHECK (template_type IN ('email', 'sms', 'push', 'system')),
    trigger_event TEXT NOT NULL,
    subject TEXT,
    content TEXT NOT NULL,
    variables JSONB DEFAULT '{}',
    is_active BOOLEAN DEFAULT TRUE,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 为通知模板表添加注释
COMMENT ON TABLE notification_templates IS '通知模板表';
COMMENT ON COLUMN notification_templates.name IS '模板名称';
COMMENT ON COLUMN notification_templates.template_type IS '模板类型：email-邮件, sms-短信, push-推送, system-系统通知';
COMMENT ON COLUMN notification_templates.trigger_event IS '触发事件';
COMMENT ON COLUMN notification_templates.subject IS '主题（邮件标题等）';
COMMENT ON COLUMN notification_templates.content IS '模板内容';
COMMENT ON COLUMN notification_templates.variables IS '模板变量（JSON格式）';
COMMENT ON COLUMN notification_templates.is_active IS '是否启用';
COMMENT ON COLUMN notification_templates.created_by IS '创建人ID';

-- 创建通知模板表索引
CREATE INDEX IF NOT EXISTS idx_notification_templates_type ON notification_templates(template_type);
CREATE INDEX IF NOT EXISTS idx_notification_templates_event ON notification_templates(trigger_event);
CREATE INDEX IF NOT EXISTS idx_notification_templates_active ON notification_templates(is_active);

-- 创建备份记录表
CREATE TABLE IF NOT EXISTS backup_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    backup_name TEXT NOT NULL,
    backup_type TEXT NOT NULL DEFAULT 'manual' CHECK (backup_type IN ('manual', 'auto', 'scheduled')),
    backup_size BIGINT,
    file_path TEXT,
    storage_location TEXT NOT NULL DEFAULT 'local' CHECK (storage_location IN ('local', 'cloud', 'both')),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'failed')),
    error_message TEXT,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

-- 为备份记录表添加注释
COMMENT ON TABLE backup_records IS '备份记录表';
COMMENT ON COLUMN backup_records.backup_name IS '备份名称';
COMMENT ON COLUMN backup_records.backup_type IS '备份类型：manual-手动, auto-自动, scheduled-定时';
COMMENT ON COLUMN backup_records.backup_size IS '备份大小（字节）';
COMMENT ON COLUMN backup_records.file_path IS '文件路径';
COMMENT ON COLUMN backup_records.storage_location IS '存储位置：local-本地, cloud-云端, both-两者';
COMMENT ON COLUMN backup_records.status IS '备份状态：pending-待开始, in_progress-进行中, completed-完成, failed-失败';
COMMENT ON COLUMN backup_records.error_message IS '错误信息';
COMMENT ON COLUMN backup_records.created_by IS '创建人ID';
COMMENT ON COLUMN backup_records.completed_at IS '完成时间';

-- 创建备份记录表索引
CREATE INDEX IF NOT EXISTS idx_backup_records_type ON backup_records(backup_type);
CREATE INDEX IF NOT EXISTS idx_backup_records_status ON backup_records(status);
CREATE INDEX IF NOT EXISTS idx_backup_records_created_at ON backup_records(created_at);

-- 创建更新时间触发器函数（如果不存在）
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 为新表创建更新时间触发器
CREATE TRIGGER update_reports_updated_at BEFORE UPDATE ON reports FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sensitive_words_updated_at BEFORE UPDATE ON sensitive_words FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_notification_templates_updated_at BEFORE UPDATE ON notification_templates FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 启用新表的行级安全策略
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE sensitive_words ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE notification_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE backup_records ENABLE ROW LEVEL SECURITY;

-- 创建安全策略
-- 举报表策略
CREATE POLICY "Admins can view all reports" ON reports
    FOR SELECT USING (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

CREATE POLICY "Admins can manage reports" ON reports
    FOR ALL USING (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

-- 敏感词表策略
CREATE POLICY "Admins can view sensitive words" ON sensitive_words
    FOR SELECT USING (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

CREATE POLICY "Admins can manage sensitive words" ON sensitive_words
    FOR ALL USING (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

-- 审核记录表策略
CREATE POLICY "Admins can view audit records" ON audit_records
    FOR SELECT USING (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

CREATE POLICY "Admins can create audit records" ON audit_records
    FOR INSERT WITH CHECK (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

-- 通知模板表策略
CREATE POLICY "Admins can view notification templates" ON notification_templates
    FOR SELECT USING (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

CREATE POLICY "Admins can manage notification templates" ON notification_templates
    FOR ALL USING (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

-- 备份记录表策略
CREATE POLICY "Admins can view backup records" ON backup_records
    FOR SELECT USING (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

CREATE POLICY "Admins can manage backup records" ON backup_records
    FOR ALL USING (
        auth.jwt() ->> 'role' = 'admin' OR 
        auth.jwt() ->> 'email' = 'admin@xinyu.com'
    );

-- 插入默认敏感词数据
INSERT INTO sensitive_words (word, word_type, action_type, severity_level) VALUES
-- 政治敏感词
('敏感政治词1', 'political', 'block', 5),
('敏感政治词2', 'political', 'block', 4),

-- 色情敏感词
('色情词汇1', 'pornographic', 'replace', 4),
('色情词汇2', 'pornographic', 'block', 5),

-- 辱骂词汇
('辱骂词1', 'abusive', 'replace', 2),
('辱骂词2', 'abusive', 'warn', 3),

-- 暴力词汇
('暴力词1', 'violent', 'replace', 4),
('暴力词2', 'violent', 'block', 5),

-- 垃圾信息
('垃圾信息1', 'spam', 'block', 2),
('垃圾信息2', 'spam', 'replace', 1)
ON CONFLICT DO NOTHING;

-- 插入默认通知模板
INSERT INTO notification_templates (name, template_type, trigger_event, subject, content, variables) VALUES
('用户注册成功通知', 'email', 'user_registered', '欢迎加入心屿', 
 '亲爱的 {{username}}，欢迎加入心屿！您的账号已成功注册。', 
 '{"username": "用户名", "email": "邮箱"}'),

('帖子审核结果通知', 'system', 'post_reviewed', '帖子审核结果', 
 '您的帖子 {{post_title}} 已被{{status}}。{{reason}}', 
 '{"post_title": "帖子标题", "status": "审核状态", "reason": "审核原因"}'),

('账号封禁通知', 'email', 'account_banned', '账号封禁通知', 
 '您的账号已被封禁。原因：{{reason}}', 
 '{"reason": "封禁原因"}')
ON CONFLICT DO NOTHING;

-- 创建视图：待审核帖子
CREATE OR REPLACE VIEW pending_reviews AS
SELECT 
    tp.id,
    tp.content,
    tp.mood,
    tp.created_at,
    tp.user_id,
    u.username as user_name,
    u.email as user_email,
    'treehole_post' as content_type
FROM treehole_posts tp
LEFT JOIN users u ON tp.user_id = u.id
WHERE tp.audit_status = 'pending' OR tp.audit_status IS NULL;

-- 创建视图：举报统计
CREATE OR REPLACE VIEW report_statistics AS
SELECT 
    r.status,
    r.target_type,
    COUNT(*) as count,
    DATE(r.created_at) as report_date
FROM reports r
GROUP BY r.status, r.target_type, DATE(r.created_at);

RAISE NOTICE '审核功能字段扩展完成！';
RAISE NOTICE '新增表：reports, sensitive_words, audit_records, notification_templates, backup_records';
RAISE NOTICE '新增视图：pending_reviews, report_statistics';
RAISE NOTICE '新增字段：treehole_posts.audit_status, audit_time, auditor_id, audit_reason';