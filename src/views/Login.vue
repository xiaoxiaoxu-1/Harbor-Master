<template>
  <div class="min-h-screen bg-bg-light flex items-center justify-center px-4 py-8">
    <!-- 登录卡片 -->
    <div class="w-full max-w-md">
      <!-- 登录表单区域 -->
      <div class="bg-white rounded-2xl shadow-login p-8">
        <!-- Logo和系统名称 -->
        <div class="text-center mb-8">
          <div class="w-16 h-16 bg-gradient-to-br from-primary to-secondary rounded-2xl flex items-center justify-center mx-auto mb-4 floating-animation">
            <i class="fas fa-heart text-white text-2xl"></i>
          </div>
          <h1 class="text-2xl font-bold text-text-primary mb-2">心屿管理后台</h1>
          <p class="text-sm text-text-secondary">欢迎回来，请登录您的账号</p>
        </div>

        <!-- 登录表单 -->
        <form @submit.prevent="handleLogin" class="space-y-6">
          <!-- 用户名输入框 -->
          <div class="space-y-2">
            <label for="username" class="block text-sm font-medium text-text-primary">用户名</label>
            <div class="relative">
              <input 
                type="text" 
                id="username" 
                v-model="form.username" 
                class="w-full pl-11 pr-4 py-3 border border-gray-300 rounded-lg form-input-focus transition-all duration-200" 
                placeholder="请输入用户名"
                required
              >
              <i class="fas fa-user absolute left-4 top-1/2 transform -translate-y-1/2 text-gray-400"></i>
            </div>
            <div v-if="errors.username" class="text-danger text-xs">
              <i class="fas fa-exclamation-circle mr-1"></i>
              <span>{{ errors.username }}</span>
            </div>
          </div>

          <!-- 密码输入框 -->
          <div class="space-y-2">
            <label for="password" class="block text-sm font-medium text-text-primary">密码</label>
            <div class="relative">
              <input 
                :type="showPassword ? 'text' : 'password'" 
                id="password" 
                v-model="form.password" 
                class="w-full pl-11 pr-11 py-3 border border-gray-300 rounded-lg form-input-focus transition-all duration-200" 
                placeholder="请输入密码"
                required
              >
              <i class="fas fa-lock absolute left-4 top-1/2 transform -translate-y-1/2 text-gray-400"></i>
              <button 
                type="button" 
                @click="togglePassword" 
                class="absolute right-4 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600"
              >
                <i :class="showPassword ? 'fas fa-eye-slash' : 'fas fa-eye'"></i>
              </button>
            </div>
            <div v-if="errors.password" class="text-danger text-xs">
              <i class="fas fa-exclamation-circle mr-1"></i>
              <span>{{ errors.password }}</span>
            </div>
          </div>

          <!-- 记住密码和忘记密码 -->
          <div class="flex items-center justify-between">
            <label class="flex items-center space-x-2 cursor-pointer">
              <input 
                type="checkbox" 
                id="remember-me" 
                v-model="form.rememberMe" 
                class="w-4 h-4 text-primary border-gray-300 rounded focus:ring-primary"
              >
              <span class="text-sm text-text-secondary">记住密码</span>
            </label>
            <button 
              type="button" 
              @click="handleForgotPassword" 
              class="text-sm text-primary hover:text-primary-dark transition-colors"
            >
              忘记密码？
            </button>
          </div>

          <!-- 登录按钮 -->
          <button 
            type="submit" 
            :disabled="loading"
            class="w-full bg-primary text-white py-3 px-4 rounded-lg font-medium login-button-hover transition-all duration-200 flex items-center justify-center space-x-2"
            :class="{ 'opacity-50 cursor-not-allowed': loading }"
          >
            <span>{{ loading ? '登录中...' : '登录' }}</span>
            <i v-if="loading" class="fas fa-spinner fa-spin"></i>
            <i v-else class="fas fa-arrow-right"></i>
          </button>
        </form>

        <!-- 登录状态提示 -->
        <div class="mt-4 text-center">
          <div v-if="message.success" class="text-success text-sm">
            <i class="fas fa-check-circle mr-1"></i>
            <span>{{ message.text }}</span>
          </div>
          <div v-if="message.error" class="text-danger text-sm">
            <i class="fas fa-exclamation-circle mr-1"></i>
            <span>{{ message.text }}</span>
          </div>
        </div>
      </div>

      <!-- 底部版权信息 -->
      <div class="text-center mt-6">
        <p class="text-xs text-text-secondary">
          © 2024 心屿管理后台. 保留所有权利.
        </p>
      </div>
    </div>

    <!-- 背景装饰元素 -->
    <div class="fixed inset-0 pointer-events-none overflow-hidden">
      <div class="absolute top-20 left-20 w-32 h-32 bg-primary bg-opacity-10 rounded-full floating-animation"></div>
      <div class="absolute bottom-40 right-32 w-24 h-24 bg-secondary bg-opacity-10 rounded-full floating-animation" style="animation-delay: -2s;"></div>
      <div class="absolute top-1/2 left-1/4 w-16 h-16 bg-tertiary bg-opacity-10 rounded-full floating-animation" style="animation-delay: -4s;"></div>
    </div>
  </div>
</template>

<script>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

export default {
  name: 'Login',
  setup() {
    const router = useRouter()
    const authStore = useAuthStore()
    
    const form = reactive({
      username: '',
      password: '',
      rememberMe: false
    })
    
    const errors = reactive({
      username: '',
      password: ''
    })
    
    const showPassword = ref(false)
    const loading = ref(false)
    const message = reactive({
      success: false,
      error: false,
      text: ''
    })

    const validateForm = () => {
      let isValid = true
      
      // 清除之前的错误
      errors.username = ''
      errors.password = ''
      
      if (!form.username.trim()) {
        errors.username = '请输入用户名'
        isValid = false
      }
      
      if (!form.password.trim()) {
        errors.password = '请输入密码'
        isValid = false
      }
      
      return isValid
    }

    const handleLogin = async () => {
      // 清除消息
      message.success = false
      message.error = false
      message.text = ''
      
      if (!validateForm()) {
        return
      }
      
      loading.value = true
      
      try {
        const result = await authStore.login({
          username: form.username.trim(),
          password: form.password
        })
        
        if (result.success) {
          message.success = true
          message.text = '登录成功，正在跳转...'
          
          // 延迟跳转
          setTimeout(() => {
            router.push('/dashboard')
          }, 1500)
        } else {
          message.error = true
          message.text = result.message || '登录失败'
        }
      } catch (error) {
        message.error = true
        message.text = '登录失败，请重试'
      } finally {
        loading.value = false
      }
    }

    const togglePassword = () => {
      showPassword.value = !showPassword.value
    }

    const handleForgotPassword = () => {
      alert('忘记密码功能正在开发中，请联系系统管理员重置密码。')
    }

    // 自动聚焦用户名输入框
    const focusUsername = () => {
      const usernameInput = document.getElementById('username')
      if (usernameInput) {
        setTimeout(() => {
          usernameInput.focus()
        }, 500)
      }
    }

    // 键盘快捷键
    const handleKeydown = (event) => {
      if (event.key === 'Enter' && !loading.value) {
        handleLogin()
      }
    }

    // 组件挂载时设置监听
    if (typeof window !== 'undefined') {
      document.addEventListener('keydown', handleKeydown)
    }

    return {
      form,
      errors,
      showPassword,
      loading,
      message,
      handleLogin,
      togglePassword,
      handleForgotPassword
    }
  }
}
</script>

<style scoped>
/* 自定义样式已通过全局CSS定义 */
</style>