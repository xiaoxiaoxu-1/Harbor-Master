-- 内容审核相关数据库表结构
-- 如果需要完整的审核功能，可以执行以下SQL来创建必要的表

-- 1. 举报表 (reports)
CREATE TABLE IF NOT EXISTS reports (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    reporter_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,  -- 举报人ID
    reported_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL, -- 被举报人ID
    target_type TEXT NOT NULL CHECK (target_type IN ('post', 'comment', 'article')), -- 举报目标类型
    target_id UUID NOT NULL, -- 举报目标ID（帖子、评论或文章的ID）
    reason TEXT, -- 举报原因
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'resolved', 'ignored')), -- 举报状态
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(), -- 创建时间
    resolved_at TIMESTAMP WITH TIME ZONE, -- 处理时间
    resolver_id UUID REFERENCES auth.users(id) ON DELETE SET NULL, -- 处理人ID
    resolution_note TEXT -- 处理说明
);

-- 2. 审核记录表 (post_audits)
CREATE TABLE IF NOT EXISTS post_audits (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    post_id UUID REFERENCES treehole_posts(id) ON DELETE CASCADE, -- 帖子ID
    auditor_id UUID REFERENCES auth.users(id) ON DELETE SET NULL, -- 审核员ID
    action TEXT NOT NULL CHECK (action IN ('approved', 'rejected', 'flagged')), -- 审核动作
    reason TEXT, -- 审核原因
    audit_time TIMESTAMP WITH TIME ZONE DEFAULT NOW(), -- 审核时间
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() -- 记录创建时间
);

-- 3. 为treehole_posts表添加审核相关字段（如果还没有的话）
-- 执行前请检查表结构，避免重复添加字段
ALTER TABLE treehole_posts 
ADD COLUMN IF NOT EXISTS status TEXT CHECK (status IN ('pending', 'approved', 'rejected', 'flagged')) DEFAULT 'pending',
ADD COLUMN IF NOT EXISTS audit_status TEXT CHECK (audit_status IN ('pending', 'approved', 'rejected', 'flagged')) DEFAULT 'pending',
ADD COLUMN IF NOT EXISTS audit_time TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS auditor_id UUID REFERENCES auth.users(id) ON DELETE SET NULL;

-- 4. 创建索引以提高查询性能
CREATE INDEX IF NOT EXISTS idx_reports_target ON reports(target_type, target_id);
CREATE INDEX IF NOT EXISTS idx_reports_status ON reports(status);
CREATE INDEX IF NOT EXISTS idx_reports_created_at ON reports(created_at);

CREATE INDEX IF NOT EXISTS idx_post_audits_post_id ON post_audits(post_id);
CREATE INDEX IF NOT EXISTS idx_post_audits_auditor_id ON post_audits(auditor_id);
CREATE INDEX IF NOT EXISTS idx_post_audits_action ON post_audits(action);

CREATE INDEX IF NOT EXISTS idx_treehole_posts_status ON treehole_posts(status);
CREATE INDEX IF NOT EXISTS idx_treehole_posts_audit_status ON treehole_posts(audit_status);
CREATE INDEX IF NOT EXISTS idx_treehole_posts_audit_time ON treehole_posts(audit_time);

-- 5. 行级安全策略 (RLS)
-- 启用RLS
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE post_audits ENABLE ROW LEVEL SECURITY;

-- 举报表的RLS策略
CREATE POLICY "Users can view reports they submitted"
    ON reports FOR SELECT
    USING (auth.uid() = reporter_id);

CREATE POLICY "Admins can view all reports"
    ON reports FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM auth.users 
            WHERE auth.users.id = auth.uid() 
            AND auth.users.raw_user_meta_data->>'role' IN ('super_admin', 'content_admin')
        )
    );

CREATE POLICY "Users can create reports"
    ON reports FOR INSERT
    WITH CHECK (auth.uid() = reporter_id);

CREATE POLICY "Admins can update reports"
    ON reports FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM auth.users 
            WHERE auth.users.id = auth.uid() 
            AND auth.users.raw_user_meta_data->>'role' IN ('super_admin', 'content_admin')
        )
    );

-- 审核记录表的RLS策略
CREATE POLICY "Admins can view all post audits"
    ON post_audits FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM auth.users 
            WHERE auth.users.id = auth.uid() 
            AND auth.users.raw_user_meta_data->>'role' IN ('super_admin', 'content_admin')
        )
    );

CREATE POLICY "Admins can create post audits"
    ON post_audits FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM auth.users 
            WHERE auth.users.id = auth.uid() 
            AND auth.users.raw_user_meta_data->>'role' IN ('super_admin', 'content_admin')
        )
    );

-- 示例数据插入（可选）
-- INSERT INTO reports (reporter_id, target_type, target_id, reason) 
-- VALUES ('current-user-id', 'post', 'some-post-id', '该内容包含不当信息');

-- INSERT INTO post_audits (post_id, auditor_id, action, reason) 
-- VALUES ('some-post-id', 'admin-user-id', 'approved', '内容符合社区规范');

COMMIT;