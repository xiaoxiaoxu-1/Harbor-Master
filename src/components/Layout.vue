<template>
  <div class="min-h-screen bg-bg-light">
    <!-- 顶部导航栏 -->
    <header class="fixed top-0 left-0 right-0 bg-white border-b border-border-light h-16 z-50">
      <div class="flex items-center justify-between h-full px-6">
        <!-- 左侧：Logo和菜单切换 -->
        <div class="flex items-center space-x-4">
          <button 
            @click="toggleSidebar"
            class="p-2 rounded-lg hover:bg-gray-100 lg:hidden sidebar-toggle"
          >
            <i class="fas fa-bars text-gray-600"></i>
          </button>
          <div class="flex items-center space-x-3">
            <div class="w-8 h-8 bg-gradient-to-br from-primary to-secondary rounded-lg flex items-center justify-center">
              <i class="fas fa-heart text-white text-sm"></i>
            </div>
            <h1 class="text-xl font-bold text-text-primary">心屿管理后台</h1>
          </div>
        </div>
        
        <!-- 中间：搜索框 -->
        <div class="hidden md:flex flex-1 max-w-md mx-8">
          <div class="relative w-full">
            <input 
              type="text" 
              placeholder="搜索用户、内容..." 
              class="w-full pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent"
            >
            <i class="fas fa-search absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400"></i>
          </div>
        </div>
        
        <!-- 右侧：通知和用户 -->
        <div class="flex items-center space-x-4">
          <button class="relative p-2 rounded-lg hover:bg-gray-100">
            <i class="fas fa-bell text-gray-600"></i>
            <span class="absolute -top-1 -right-1 w-3 h-3 bg-danger rounded-full"></span>
          </button>
          <div class="flex items-center space-x-3 user-menu-container">
            <img 
              :src="authStore.user?.avatar || 'https://s.coze.cn/image/asCDH41bcpc/'" 
              alt="管理员头像" 
              class="w-8 h-8 rounded-full"
            >
            <span class="hidden md:block text-sm font-medium text-text-primary">{{ authStore.user?.name || '管理员' }}</span>
            <div class="relative">
              <button 
                @click="toggleUserMenu"
                class="p-1 rounded-lg hover:bg-gray-100"
              >
                <i class="fas fa-chevron-down text-gray-400 text-xs"></i>
              </button>
              
              <!-- 用户菜单下拉 -->
              <div v-if="showUserMenu" class="absolute right-0 mt-2 w-48 bg-white rounded-lg shadow-lg border border-gray-200 z-50">
                <div class="py-1">
                  <router-link 
                    to="/personal-center" 
                    class="block px-4 py-2 text-sm text-gray-700 hover:bg-gray-100"
                    @click="showUserMenu = false"
                  >
                    <i class="fas fa-user mr-2"></i>个人中心
                  </router-link>
                  <button 
                    @click="logout"
                    class="block w-full text-left px-4 py-2 text-sm text-gray-700 hover:bg-gray-100"
                  >
                    <i class="fas fa-sign-out-alt mr-2"></i>退出登录
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </header>

    <!-- 左侧菜单 -->
    <aside 
      :class="[
        'fixed left-0 top-16 bottom-0 w-60 bg-white border-r border-border-light sidebar-transition z-40',
        showSidebar ? 'translate-x-0' : 'lg:translate-x-0 -translate-x-full'
      ]"
    >
      <nav class="p-4 space-y-2">
        <router-link 
          to="/dashboard" 
          class="menu-item flex items-center space-x-3 px-4 py-3 rounded-lg text-sm font-medium"
          :class="[isActive('/dashboard') ? 'menu-item-active' : 'text-text-secondary']"
          @click="closeSidebar"
        >
          <i class="fas fa-tachometer-alt w-5"></i>
          <span>仪表盘</span>
        </router-link>
        
        <router-link 
          to="/user-management" 
          class="menu-item flex items-center space-x-3 px-4 py-3 rounded-lg text-sm font-medium"
          :class="[isActive('/user-management') ? 'menu-item-active' : 'text-text-secondary']"
          @click="closeSidebar"
        >
          <i class="fas fa-users w-5"></i>
          <span>用户管理</span>
        </router-link>
        
        <router-link 
          to="/content-review" 
          class="menu-item flex items-center space-x-3 px-4 py-3 rounded-lg text-sm font-medium"
          :class="[isActive('/content-review') ? 'menu-item-active' : 'text-text-secondary']"
          @click="closeSidebar"
        >
          <i class="fas fa-moderator-tools w-5"></i>
          <span>内容审核</span>
        </router-link>
        
        <router-link 
          to="/data-analytics" 
          class="menu-item flex items-center space-x-3 px-4 py-3 rounded-lg text-sm font-medium"
          :class="[isActive('/data-analytics') ? 'menu-item-active' : 'text-text-secondary']"
          @click="closeSidebar"
        >
          <i class="fas fa-chart-line w-5"></i>
          <span>数据分析</span>
        </router-link>
        
        <router-link 
          to="/content-management" 
          class="menu-item flex items-center space-x-3 px-4 py-3 rounded-lg text-sm font-medium"
          :class="[isActive('/content-management') ? 'menu-item-active' : 'text-text-secondary']"
          @click="closeSidebar"
        >
          <i class="fas fa-file-alt w-5"></i>
          <span>资料库管理</span>
        </router-link>
        
        <router-link 
          to="/system-settings" 
          class="menu-item flex items-center space-x-3 px-4 py-3 rounded-lg text-sm font-medium"
          :class="[isActive('/system-settings') ? 'menu-item-active' : 'text-text-secondary']"
          @click="closeSidebar"
        >
          <i class="fas fa-cog w-5"></i>
          <span>系统设置</span>
        </router-link>
        
        <router-link 
          to="/operation-log" 
          class="menu-item flex items-center space-x-3 px-4 py-3 rounded-lg text-sm font-medium"
          :class="[isActive('/operation-log') ? 'menu-item-active' : 'text-text-secondary']"
          @click="closeSidebar"
        >
          <i class="fas fa-history w-5"></i>
          <span>操作日志</span>
        </router-link>
        
        <router-link 
          to="/personal-center" 
          class="menu-item flex items-center space-x-3 px-4 py-3 rounded-lg text-sm font-medium"
          :class="[isActive('/personal-center') ? 'menu-item-active' : 'text-text-secondary']"
          @click="closeSidebar"
        >
          <i class="fas fa-user w-5"></i>
          <span>个人中心</span>
        </router-link>
      </nav>
    </aside>

    <!-- 主内容区 -->
    <main class="lg:ml-60 pt-16 min-h-screen">
      <div class="p-6">
        <slot />
      </div>
    </main>

    <!-- 侧边栏遮罩层 -->
    <div 
      v-if="showSidebar"
      @click="closeSidebar"
      class="fixed inset-0 bg-black bg-opacity-50 z-30 lg:hidden"
    ></div>
  </div>
</template>

<script>
import { ref, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

export default {
  name: 'Layout',
  setup() {
    const route = useRoute()
    const router = useRouter()
    const authStore = useAuthStore()
    
    const showSidebar = ref(false)
    const showUserMenu = ref(false)

    const isActive = (path) => {
      return route.path === path
    }

    const toggleSidebar = () => {
      showSidebar.value = !showSidebar.value
    }

    const closeSidebar = () => {
      showSidebar.value = false
    }

    const toggleUserMenu = (event) => {
      event.stopPropagation()
      showUserMenu.value = !showUserMenu.value
    }

    const logout = async () => {
      await authStore.logout()
      router.push('/login')
      showUserMenu.value = false
    }

    // 点击外部关闭用户菜单
    const handleClickOutside = (event) => {
      if (!event.target.closest('.user-menu-container')) {
        showUserMenu.value = false
      }
      if (!event.target.closest('.sidebar-toggle')) {
        showSidebar.value = false
      }
    }

    onMounted(() => {
      document.addEventListener('click', handleClickOutside)
    })

    onUnmounted(() => {
      document.removeEventListener('click', handleClickOutside)
    })

    return {
      authStore,
      showSidebar,
      showUserMenu,
      isActive,
      toggleSidebar,
      closeSidebar,
      toggleUserMenu,
      logout
    }
  }
}
</script>

<style scoped>
.sidebar-transition {
  transition: width 0.3s ease-in-out;
}

.menu-item-active {
  background-color: #f3f4f6;
  border-right: 3px solid #6366f1;
  color: #6366f1;
}

.menu-item:hover {
  background-color: #f9fafb;
  color: #6366f1;
}
</style>