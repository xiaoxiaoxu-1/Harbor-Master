import { defineStore } from 'pinia'
import { supabase } from '../utils/supabase'

export const useAuthStore = defineStore('auth', {
  state: () => ({
    isAuthenticated: false,
    user: null,
    session: null
  }),

  getters: {
    isLoggedIn: (state) => state.isAuthenticated,
    currentUser: (state) => state.user
  },

  actions: {
    async initializeAuth() {
      try {
        // 获取当前会话
        const { data: { session }, error } = await supabase.auth.getSession()
        
        if (error) {
          console.error('获取会话失败:', error)
          return
        }

        if (session) {
          this.session = session
          this.isAuthenticated = true
          
          // 获取用户信息
          await this.getUserProfile(session.user.id)
        }
      } catch (error) {
        console.error('初始化认证失败:', error)
      }
    },

    async login(credentials) {
      try {
        // 使用Supabase认证
        const { data, error } = await supabase.auth.signInWithPassword({
          email: credentials.username, // 使用邮箱作为用户名
          password: credentials.password
        })

        if (error) {
          // 如果是认证错误，尝试使用模拟登录作为fallback
          if (error.message.includes('Invalid login credentials')) {
            // 模拟管理员登录
            if (credentials.username === 'admin' && credentials.password === 'admin123') {
              // 创建模拟用户
              this.isAuthenticated = true
              this.user = {
                id: 'mock-admin-id',
                username: 'admin',
                name: '管理员',
                avatar: 'https://s.coze.cn/image/asCDH41bcpc/',
                role: 'admin',
                email: 'admin@xinyu.com'
              }
              
              // 存储到localStorage
              localStorage.setItem('user', JSON.stringify(this.user))
              localStorage.setItem('isAuthenticated', 'true')
              
              return { success: true }
            }
          }
          
          return { success: false, message: error.message }
        }

        if (data.session) {
          this.session = data.session
          this.isAuthenticated = true
          
          // 获取用户信息
          await this.getUserProfile(data.user.id)
          
          return { success: true }
        }
        
        return { success: false, message: '登录失败' }
      } catch (error) {
        console.error('登录失败:', error)
        return { success: false, message: '登录失败，请重试' }
      }
    },

    async getUserProfile(userId) {
      try {
        // 从users表获取用户信息
        const { data, error } = await supabase
          .from('users')
          .select('*')
          .eq('id', userId)
          .single()

        if (error) {
          // 如果用户不存在，创建默认用户信息
          if (error.code === 'PGRST116') {
            this.user = {
              id: userId,
              username: 'admin',
              name: '管理员',
              avatar: 'https://s.coze.cn/image/asCDH41bcpc/',
              role: 'admin',
              email: 'admin@xinyu.com',
              status: 'active'
            }
            
            // 尝试创建用户记录
            await this.createUserProfile(this.user)
          } else {
            throw error
          }
        } else {
          this.user = data
        }
        
        // 存储到localStorage
        localStorage.setItem('user', JSON.stringify(this.user))
        localStorage.setItem('isAuthenticated', 'true')
        
      } catch (error) {
        console.error('获取用户信息失败:', error)
        // 创建模拟用户作为fallback
        this.user = {
          id: userId,
          username: 'admin',
          name: '管理员',
          avatar: 'https://s.coze.cn/image/asCDH41bcpc/',
          role: 'admin',
          email: 'admin@xinyu.com',
          status: 'active'
        }
        
        localStorage.setItem('user', JSON.stringify(this.user))
        localStorage.setItem('isAuthenticated', 'true')
      }
    },

    async createUserProfile(userData) {
      try {
        const { error } = await supabase
          .from('users')
          .insert([{
            id: userData.id,
            username: userData.username,
            email: userData.email,
            role: userData.role,
            status: userData.status,
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          }])

        if (error) {
          console.warn('创建用户记录失败:', error)
        }
      } catch (error) {
        console.warn('创建用户记录异常:', error)
      }
    },

    async logout() {
      try {
        // 登出Supabase
        const { error } = await supabase.auth.signOut()
        
        if (error) {
          console.error('登出失败:', error)
        }
      } catch (error) {
        console.error('登出异常:', error)
      }
      
      // 清除状态
      this.isAuthenticated = false
      this.user = null
      this.session = null
      
      // 清除localStorage
      localStorage.removeItem('user')
      localStorage.removeItem('isAuthenticated')
    },

    async updateUser(userData) {
      if (this.user) {
        this.user = { ...this.user, ...userData }
        localStorage.setItem('user', JSON.stringify(this.user))
        
        // 如果用户已认证，更新数据库记录
        if (this.user.id && this.user.id !== 'mock-admin-id') {
          try {
            const { error } = await supabase
              .from('users')
              .update({
                ...userData,
                updated_at: new Date().toISOString()
              })
              .eq('id', this.user.id)

            if (error) {
              console.error('更新用户信息失败:', error)
            }
          } catch (error) {
            console.error('更新用户信息异常:', error)
          }
        }
      }
    }
  }
})