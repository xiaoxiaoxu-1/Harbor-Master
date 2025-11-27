<template>
  <Layout>
    <!-- 页面头部 -->
    <div class="mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h2 class="text-2xl font-bold text-text-primary">个人中心</h2>
          <nav class="flex items-center space-x-2 text-sm text-text-secondary mt-1">
            <span>首页</span>
            <i class="fas fa-chevron-right text-xs"></i>
            <span>个人中心</span>
          </nav>
        </div>
      </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
      <!-- 左侧：个人信息 -->
      <div class="lg:col-span-1">
        <div class="bg-white rounded-xl shadow-card p-6">
          <!-- 头像区域 -->
          <div class="text-center mb-6">
            <div class="relative inline-block">
              <img 
                :src="authStore.user?.avatar" 
                alt="用户头像" 
                class="w-24 h-24 rounded-full mx-auto border-4 border-white shadow-lg"
              >
              <button class="absolute bottom-0 right-0 bg-primary text-white p-2 rounded-full hover:bg-primary-dark">
                <i class="fas fa-camera text-xs"></i>
              </button>
            </div>
            <h3 class="text-lg font-semibold text-text-primary mt-4">{{ authStore.user?.name }}</h3>
            <p class="text-sm text-text-secondary">{{ authStore.user?.username }}</p>
          </div>

          <!-- 统计信息 -->
          <div class="space-y-4">
            <div class="flex justify-between items-center">
              <span class="text-sm text-text-secondary">登录次数</span>
              <span class="text-sm font-medium text-text-primary">156</span>
            </div>
            <div class="flex justify-between items-center">
              <span class="text-sm text-text-secondary">最后登录时间</span>
              <span class="text-sm font-medium text-text-primary">2024-01-20 14:30</span>
            </div>
            <div class="flex justify-between items-center">
              <span class="text-sm text-text-secondary">操作记录</span>
              <span class="text-sm font-medium text-text-primary">1,247</span>
            </div>
          </div>
        </div>
      </div>

      <!-- 右侧：编辑表单 -->
      <div class="lg:col-span-2">
        <div class="bg-white rounded-xl shadow-card p-6">
          <h3 class="text-lg font-semibold text-text-primary mb-6">编辑个人信息</h3>
          
          <form class="space-y-6">
            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label class="block text-sm font-medium text-text-primary mb-2">姓名</label>
                <input 
                  type="text" 
                  v-model="userForm.name" 
                  class="w-full border border-gray-300 rounded-lg px-3 py-2"
                >
              </div>
              
              <div>
                <label class="block text-sm font-medium text-text-primary mb-2">用户名</label>
                <input 
                  type="text" 
                  v-model="userForm.username" 
                  class="w-full border border-gray-300 rounded-lg px-3 py-2"
                  disabled
                >
              </div>
            </div>

            <div>
              <label class="block text-sm font-medium text-text-primary mb-2">邮箱</label>
              <input 
                type="email" 
                v-model="userForm.email" 
                class="w-full border border-gray-300 rounded-lg px-3 py-2"
              >
            </div>

            <div>
              <label class="block text-sm font-medium text-text-primary mb-2">手机号码</label>
              <input 
                type="tel" 
                v-model="userForm.phone" 
                class="w-full border border-gray-300 rounded-lg px-3 py-2"
              >
            </div>

            <div>
              <label class="block text-sm font-medium text-text-primary mb-2">个人简介</label>
              <textarea 
                v-model="userForm.bio" 
                rows="3" 
                class="w-full border border-gray-300 rounded-lg px-3 py-2"
                placeholder="介绍一下自己..."
              ></textarea>
            </div>

            <div class="flex justify-end space-x-3">
              <button 
                type="button" 
                @click="resetForm" 
                class="px-4 py-2 bg-gray-200 text-gray-700 rounded-lg hover:bg-gray-300"
              >
                重置
              </button>
              <button 
                type="button" 
                @click="saveProfile" 
                class="px-4 py-2 bg-primary text-white rounded-lg hover:bg-primary-dark"
              >
                保存更改
              </button>
            </div>
          </form>

          <!-- 修改密码 -->
          <div class="mt-8 pt-6 border-t border-gray-200">
            <h4 class="text-md font-semibold text-text-primary mb-4">修改密码</h4>
            
            <form class="space-y-4">
              <div>
                <label class="block text-sm font-medium text-text-primary mb-2">当前密码</label>
                <input 
                  type="password" 
                  v-model="passwordForm.currentPassword" 
                  class="w-full border border-gray-300 rounded-lg px-3 py-2"
                >
              </div>
              
              <div>
                <label class="block text-sm font-medium text-text-primary mb-2">新密码</label>
                <input 
                  type="password" 
                  v-model="passwordForm.newPassword" 
                  class="w-full border border-gray-300 rounded-lg px-3 py-2"
                >
              </div>
              
              <div>
                <label class="block text-sm font-medium text-text-primary mb-2">确认新密码</label>
                <input 
                  type="password" 
                  v-model="passwordForm.confirmPassword" 
                  class="w-full border border-gray-300 rounded-lg px-3 py-2"
                >
              </div>
              
              <div class="flex justify-end">
                <button 
                  type="button" 
                  @click="changePassword" 
                  class="px-4 py-2 bg-primary text-white rounded-lg hover:bg-primary-dark"
                >
                  修改密码
                </button>
              </div>
            </form>
          </div>
        </div>
      </div>
    </div>
  </Layout>
</template>

<script>
import { ref, reactive } from 'vue'
import { useAuthStore } from '../stores/auth'
import Layout from '../components/Layout.vue'

export default {
  name: 'PersonalCenter',
  components: {
    Layout
  },
  setup() {
    const authStore = useAuthStore()
    
    const userForm = reactive({
      name: authStore.user?.name || '',
      username: authStore.user?.username || '',
      email: authStore.user?.email || '',
      phone: authStore.user?.phone || '',
      bio: authStore.user?.bio || ''
    })
    
    const passwordForm = reactive({
      currentPassword: '',
      newPassword: '',
      confirmPassword: ''
    })

    const saveProfile = async () => {
      try {
        // 模拟保存操作
        await new Promise(resolve => setTimeout(resolve, 1000))
        
        // 更新用户信息
        authStore.updateUser(userForm)
        
        alert('个人信息更新成功！')
      } catch (error) {
        alert('保存失败，请重试')
      }
    }

    const resetForm = () => {
      Object.assign(userForm, {
        name: authStore.user?.name || '',
        username: authStore.user?.username || '',
        email: authStore.user?.email || '',
        phone: authStore.user?.phone || '',
        bio: authStore.user?.bio || ''
      })
    }

    const changePassword = async () => {
      if (passwordForm.newPassword !== passwordForm.confirmPassword) {
        alert('新密码和确认密码不一致')
        return
      }
      
      if (passwordForm.newPassword.length < 6) {
        alert('密码长度至少6位')
        return
      }
      
      try {
        // 模拟修改密码操作
        await new Promise(resolve => setTimeout(resolve, 1000))
        
        // 清空密码表单
        Object.assign(passwordForm, {
          currentPassword: '',
          newPassword: '',
          confirmPassword: ''
        })
        
        alert('密码修改成功！')
      } catch (error) {
        alert('密码修改失败，请重试')
      }
    }

    return {
      authStore,
      userForm,
      passwordForm,
      saveProfile,
      resetForm,
      changePassword
    }
  }
}
</script>

<style scoped>
/* 样式已通过全局CSS定义 */
</style>