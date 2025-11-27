import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY

// 创建Supabase客户端
export const supabase = createClient(supabaseUrl, supabaseKey, {
  auth: {
    autoRefreshToken: true,
    persistSession: true,
    detectSessionInUrl: true
  }
})

// 用户管理相关函数
export const userApi = {
  // 获取用户列表
  async getUsers(page = 1, pageSize = 10, filters = {}) {
    try {
      let query = supabase
        .from('users')
        .select('*', { count: 'exact' })
        .range((page - 1) * pageSize, page * pageSize - 1)

      // 应用筛选条件
      if (filters.status) {
        query = query.eq('status', filters.status)
      }
      if (filters.role) {
        query = query.eq('role', filters.role)
      }
      if (filters.search) {
        query = query.or(`username.ilike.%${filters.search}%,email.ilike.%${filters.search}%`)
      }

      const { data, error, count } = await query
      
      if (error) throw error
      
      return {
        data: data || [],
        total: count || 0,
        page,
        pageSize
      }
    } catch (error) {
      console.error('获取用户列表失败:', error)
      throw error
    }
  },

  // 创建用户
  async createUser(userData) {
    try {
      const { data, error } = await supabase
        .from('users')
        .insert([{
          ...userData,
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString()
        }])
        .select()
        .single()

      if (error) throw error
      return data
    } catch (error) {
      console.error('创建用户失败:', error)
      throw error
    }
  },

  // 更新用户
  async updateUser(userId, updates) {
    try {
      const { data, error } = await supabase
        .from('users')
        .update({
          ...updates,
          updated_at: new Date().toISOString()
        })
        .eq('id', userId)
        .select()
        .single()

      if (error) throw error
      return data
    } catch (error) {
      console.error('更新用户失败:', error)
      throw error
    }
  },

  // 删除用户
  async deleteUser(userId) {
    try {
      const { error } = await supabase
        .from('users')
        .delete()
        .eq('id', userId)

      if (error) throw error
      return true
    } catch (error) {
      console.error('删除用户失败:', error)
      throw error
    }
  }
}

// 文章管理相关函数
export const articleApi = {
  // 获取文章列表
  async getArticles(page = 1, pageSize = 10, filters = {}) {
    try {
      let query = supabase
        .from('knowledge_articles')
        .select(`*`, { count: 'exact' })
        .range((page - 1) * pageSize, page * pageSize - 1)

      // 应用筛选条件
      if (filters.status) {
        query = query.eq('is_published', filters.status === 'published')
      }
      if (filters.category) {
        query = query.eq('category', filters.category)
      }
      if (filters.search) {
        query = query.or(`title.ilike.%${filters.search}%,content.ilike.%${filters.search}%`)
      }

      const { data, error, count } = await query
      
      if (error) throw error
      
      return {
        data: data || [],
        total: count || 0,
        page,
        pageSize
      }
    } catch (error) {
      console.error('获取文章列表失败:', error)
      throw error
    }
  },

  // 创建文章
  async createArticle(articleData) {
    try {
      const { data, error } = await supabase
        .from('knowledge_articles')
        .insert([{
          ...articleData,
          view_count: 0,
          like_count: 0,
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString()
        }])
        .select()
        .single()

      if (error) throw error
      return data
    } catch (error) {
      console.error('创建文章失败:', error)
      throw error
    }
  },

  // 更新文章
  async updateArticle(articleId, updates) {
    try {
      const { data, error } = await supabase
        .from('knowledge_articles')
        .update({
          ...updates,
          updated_at: new Date().toISOString()
        })
        .eq('id', articleId)
        .select()
        .single()

      if (error) throw error
      return data
    } catch (error) {
      console.error('更新文章失败:', error)
      throw error
    }
  },

  // 删除文章
  async deleteArticle(articleId) {
    try {
      const { error } = await supabase
        .from('knowledge_articles')
        .delete()
        .eq('id', articleId)

      if (error) throw error
      return true
    } catch (error) {
      console.error('删除文章失败:', error)
      throw error
    }
  }
}

// 审核相关函数
export const auditApi = {
  // 获取待审核内容 - 使用现有表的简化版本
  async getPendingAudits() {
    try {
      // 由于没有audit_logs表，我们使用knowledge_articles和treehole_posts
      const [articles, posts] = await Promise.all([
        supabase
          .from('knowledge_articles')
          .select('*')
          .eq('is_published', false)
          .order('created_at', { ascending: false }),
        supabase
          .from('treehole_posts')
          .select('*')
          .order('created_at', { ascending: false })
      ])

      if (articles.error) throw articles.error
      if (posts.error) throw posts.error

      // 转换格式
      const auditItems = [
        ...articles.data.map(item => ({
          ...item,
          target_type: 'article',
          target_id: item.id,
          title: item.title,
          content: item.content,
          created_at: item.created_at
        })),
        ...posts.data.map(item => ({
          ...item,
          target_type: 'post',
          target_id: item.id,
          title: '树洞内容',
          content: item.content,
          created_at: item.created_at
        }))
      ]

      return auditItems
    } catch (error) {
      console.error('获取待审核内容失败:', error)
      throw error
    }
  },

  // 审核文章/帖子 - 完整版本
  async auditArticle(targetId, targetType, status, reason = '') {
    try {
      let result
      if (targetType === 'article') {
        result = await supabase
          .from('knowledge_articles')
          .update({
            is_published: status === 'approved',
            updated_at: new Date().toISOString()
          })
          .eq('id', targetId)
      } else if (targetType === 'post') {
        // 更新帖子审核状态
        result = await supabase
          .from('treehole_posts')
          .update({
            audit_status: status,
            audit_time: new Date().toISOString(),
            audit_reason: reason,
            auditor_id: 'current_admin' // 应该从auth store获取当前用户ID
          })
          .eq('id', targetId)
        
        // 创建审核记录
        if (!result.error) {
          await supabase
            .from('audit_records')
            .insert({
              target_id: targetId,
              target_type: 'post',
              action: status === 'approved' ? 'approve' : 'reject',
              new_status: status,
              reason: reason,
              admin_id: 'current_admin'
            })
        }
      }

      if (result.error) throw result.error
      return { success: true }
    } catch (error) {
      console.error('审核文章失败:', error)
      throw error
    }
  }
}

// 统计相关函数
export const analyticsApi = {
  // 获取仪表盘统计数据
  async getDashboardStats() {
    try {
      // 获取用户统计
      const { count: totalUsers } = await supabase
        .from('users')
        .select('*', { count: 'exact', head: true })

      // 获取文章统计
      const { count: totalArticles } = await supabase
        .from('knowledge_articles')
        .select('*', { count: 'exact', head: true })

      const { count: publishedArticles } = await supabase
        .from('knowledge_articles')
        .select('*', { count: 'exact', head: true })
        .eq('is_published', true)

      // 获取树洞统计
      const { count: totalPosts } = await supabase
        .from('treehole_posts')
        .select('*', { count: 'exact', head: true })

      // 获取总浏览量
      const { data: viewStats } = await supabase
        .from('knowledge_articles')
        .select('view_count')

      const totalViews = viewStats?.reduce((sum, article) => sum + (article.view_count || 0), 0) || 0

      // 待审核内容统计
      const { count: pendingArticles } = await supabase
        .from('knowledge_articles')
        .select('*', { count: 'exact', head: true })
        .eq('is_published', false)

      return {
        totalUsers: totalUsers || 0,
        totalArticles: totalArticles || 0,
        publishedArticles: publishedArticles || 0,
        totalPosts: totalPosts || 0,
        pendingAudits: pendingArticles || 0,
        totalViews
      }
    } catch (error) {
      console.error('获取统计数据失败:', error)
      throw error
    }
  }
}

// 验证连接
export const testConnection = async () => {
  try {
    const { data, error } = await supabase
      .from('users')
      .select('*')
      .limit(1)
    
    if (error) {
      console.error('Supabase连接测试失败:', error)
      return false
    }
    
    console.log('Supabase连接成功')
    return true
  } catch (error) {
    console.error('Supabase连接测试异常:', error)
    return false
  }
}

export default supabase