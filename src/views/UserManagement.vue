<template>
  <Layout>
    <!-- 页面头部 -->
    <div class="mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h2 class="text-2xl font-bold text-text-primary">用户管理</h2>
          <nav class="flex items-center space-x-2 text-sm text-text-secondary mt-1">
            <span>首页</span>
            <i class="fas fa-chevron-right text-xs"></i>
            <span>用户管理</span>
          </nav>
        </div>
        <div class="flex items-center space-x-3">
          <button class="px-4 py-2 bg-primary text-white rounded-lg text-sm font-medium hover:bg-primary-dark" @click="refreshUsers">
            <i class="fas fa-sync-alt mr-2"></i>刷新
          </button>
        </div>
      </div>
    </div>

    <!-- 用户统计卡片 -->
    <div class="grid grid-cols-1 md:grid-cols-4 gap-6 mb-6">
      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center">
          <div class="p-3 bg-blue-100 rounded-lg">
            <i class="fas fa-users text-blue-600 text-lg"></i>
          </div>
          <div class="ml-4">
            <div class="text-2xl font-bold text-gray-900">{{ stats.totalUsers }}</div>
            <div class="text-sm text-gray-500">总用户数</div>
          </div>
        </div>
      </div>
      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center">
          <div class="p-3 bg-green-100 rounded-lg">
            <i class="fas fa-user-check text-green-600 text-lg"></i>
          </div>
          <div class="ml-4">
            <div class="text-2xl font-bold text-gray-900">{{ stats.activeUsers }}</div>
            <div class="text-sm text-gray-500">活跃用户</div>
          </div>
        </div>
      </div>
      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center">
          <div class="p-3 bg-yellow-100 rounded-lg">
            <i class="fas fa-user-clock text-yellow-600 text-lg"></i>
          </div>
          <div class="ml-4">
            <div class="text-2xl font-bold text-gray-900">{{ stats.pendingUsers }}</div>
            <div class="text-sm text-gray-500">待审核用户</div>
          </div>
        </div>
      </div>
      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center">
          <div class="p-3 bg-red-100 rounded-lg">
            <i class="fas fa-user-slash text-red-600 text-lg"></i>
          </div>
          <div class="ml-4">
            <div class="text-2xl font-bold text-gray-900">{{ stats.bannedUsers }}</div>
            <div class="text-sm text-gray-500">封禁用户</div>
          </div>
        </div>
      </div>
    </div>

    <!-- 搜索和筛选区域 -->
    <div class="bg-white rounded-xl shadow-card p-6 mb-6">
      <div class="grid grid-cols-1 md:grid-cols-5 gap-4">
        <div class="md:col-span-2">
          <div class="relative">
            <input 
              v-model="searchKeyword"
              type="text" 
              placeholder="搜索用户名、邮箱..." 
              class="w-full pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent"
              @keyup.enter="searchUsers"
            >
            <i class="fas fa-search absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400"></i>
          </div>
        </div>
        <div>
          <select v-model="filterStatus" class="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm" @change="filterUsers">
            <option value="">全部状态</option>
            <option value="active">活跃</option>
            <option value="pending">待审核</option>
            <option value="banned">已封禁</option>
          </select>
        </div>
        <div>
          <select v-model="filterRole" class="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm" @change="filterUsers">
            <option value="">全部角色</option>
            <option value="normal">普通用户</option>
            <option value="admin">管理员</option>
          </select>
        </div>
        <div>
          <button @click="resetFilters" class="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm hover:bg-gray-50">
            重置筛选
          </button>
        </div>
      </div>
    </div>

    <!-- 加载状态 -->
    <div v-if="loading" class="flex justify-center items-center py-12">
      <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
    </div>

    <!-- 用户列表 -->
    <div v-else class="bg-white rounded-xl shadow-card overflow-hidden">
      <div class="overflow-x-auto">
        <table class="w-full">
          <thead>
            <tr class="bg-gray-50 border-b border-gray-200">
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">用户信息</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">注册时间</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">角色</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">状态</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">发帖数</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">操作</th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-for="user in users" :key="user.id" class="hover:bg-gray-50">
              <td class="px-6 py-4 whitespace-nowrap">
                <div class="flex items-center">
                  <img :src="user.avatar || 'https://s.coze.cn/image/asCDH41bcpc/'" :alt="user.username" class="w-10 h-10 rounded-full">
                  <div class="ml-4">
                    <div class="text-sm font-medium text-gray-900">{{ user.username || '匿名用户' }}</div>
                    <div class="text-sm text-gray-500">{{ user.email }}</div>
                  </div>
                </div>
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{{ formatDate(user.created_at) }}</td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span :class="getRoleClass(user.role)" class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full">
                  {{ getRoleText(user.role) }}
                </span>
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span :class="getStatusClass(user.status)" class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full">
                  {{ getStatusText(user.status) }}
                </span>
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{{ user.post_count || 0 }}</td>
              <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                <div class="flex space-x-2">
                  <button 
                    v-if="user.status === 'pending'" 
                    @click="approveUser(user.id)"
                    class="text-green-600 hover:text-green-900"
                  >
                    审核通过
                  </button>
                  <button 
                    v-if="user.status === 'active'" 
                    @click="banUser(user.id)"
                    class="text-red-600 hover:text-red-900"
                  >
                    封禁
                  </button>
                  <button 
                    v-if="user.status === 'banned'" 
                    @click="unbanUser(user.id)"
                    class="text-blue-600 hover:text-blue-900"
                  >
                    解封
                  </button>
                  <button 
                    @click="viewUserDetails(user)"
                    class="text-indigo-600 hover:text-indigo-900"
                  >
                    详情
                  </button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
      
      <!-- 空状态 -->
      <div v-if="users.length === 0" class="py-12 text-center">
        <i class="fas fa-users text-gray-300 text-4xl mb-4"></i>
        <p class="text-gray-500">暂无用户数据</p>
      </div>
      
      <!-- 分页 -->
      <div v-if="users.length > 0" class="px-6 py-4 bg-gray-50 border-t border-gray-200">
        <div class="flex items-center justify-between">
          <div class="text-sm text-gray-700">
            显示 <span class="font-medium">{{ (currentPage - 1) * pageSize + 1 }}-{{ Math.min(currentPage * pageSize, totalCount) }}</span> 共 <span class="font-medium">{{ totalCount }}</span> 条记录
          </div>
          <div class="flex space-x-2">
            <button 
              @click="prevPage" 
              :disabled="currentPage === 1"
              :class="['px-3 py-1 border rounded text-sm', currentPage === 1 ? 'cursor-not-allowed text-gray-400' : 'hover:bg-gray-50']"
            >
              上一页
            </button>
            <button 
              v-for="page in pages" 
              :key="page"
              @click="goToPage(page)"
              :class="['px-3 py-1 border rounded text-sm', currentPage === page ? 'bg-primary text-white' : 'hover:bg-gray-50']"
            >
              {{ page }}
            </button>
            <button 
              @click="nextPage" 
              :disabled="currentPage === totalPages"
              :class="['px-3 py-1 border rounded text-sm', currentPage === totalPages ? 'cursor-not-allowed text-gray-400' : 'hover:bg-gray-50']"
            >
              下一页
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- 用户详情模态框 -->
    <div v-if="showUserModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-xl shadow-lg w-full max-w-2xl mx-4">
        <div class="flex justify-between items-center p-6 border-b">
          <h3 class="text-lg font-semibold">用户详情</h3>
          <button @click="closeUserModal" class="text-gray-400 hover:text-gray-600">
            <i class="fas fa-times"></i>
          </button>
        </div>
        <div class="p-6">
          <div v-if="selectedUser" class="space-y-4">
            <div class="grid grid-cols-2 gap-4">
              <div>
                <label class="text-sm text-gray-500">用户名</label>
                <p class="font-medium">{{ selectedUser.username || '匿名用户' }}</p>
              </div>
              <div>
                <label class="text-sm text-gray-500">邮箱</label>
                <p class="font-medium">{{ selectedUser.email }}</p>
              </div>
              <div>
                <label class="text-sm text-gray-500">角色</label>
                <p class="font-medium">{{ getRoleText(selectedUser.role) }}</p>
              </div>
              <div>
                <label class="text-sm text-gray-500">状态</label>
                <p class="font-medium">{{ getStatusText(selectedUser.status) }}</p>
              </div>
              <div>
                <label class="text-sm text-gray-500">注册时间</label>
                <p class="font-medium">{{ formatDate(selectedUser.created_at) }}</p>
              </div>
              <div>
                <label class="text-sm text-gray-500">最后登录</label>
                <p class="font-medium">{{ formatDate(selectedUser.last_sign_in_at) }}</p>
              </div>
            </div>
          </div>
        </div>
        <div class="flex justify-end p-6 border-t">
          <button @click="closeUserModal" class="px-4 py-2 bg-gray-300 text-gray-700 rounded-lg hover:bg-gray-400">
            关闭
          </button>
        </div>
      </div>
    </div>
  </Layout>
</template>

<script>
import { ref, onMounted, computed } from 'vue'
import { supabase } from '../utils/supabase'
import Layout from '../components/Layout.vue'

export default {
  name: 'UserManagement',
  components: {
    Layout
  },
  setup() {
    // 响应式数据
    const users = ref([])
    const loading = ref(false)
    const searchKeyword = ref('')
    const filterStatus = ref('')
    const filterRole = ref('')
    const currentPage = ref(1)
    const pageSize = ref(10)
    const totalCount = ref(0)
    const showUserModal = ref(false)
    const selectedUser = ref(null)

    // 统计数据
    const stats = ref({
      totalUsers: 0,
      activeUsers: 0,
      pendingUsers: 0,
      bannedUsers: 0
    })

    // 计算属性
    const totalPages = computed(() => Math.ceil(totalCount.value / pageSize.value))
    const pages = computed(() => {
      const total = totalPages.value
      const current = currentPage.value
      const pages = []
      
      for (let i = Math.max(1, current - 2); i <= Math.min(total, current + 2); i++) {
        pages.push(i)
      }
      return pages
    })

    // 方法
    const loadUsers = async () => {
      loading.value = true
      try {
        let query = supabase
          .from('users')
          .select('*', { count: 'exact' })

        // 应用搜索条件
        if (searchKeyword.value) {
          query = query.or(`username.ilike.%${searchKeyword.value}%,email.ilike.%${searchKeyword.value}%`)
        }

        // 由于数据库中没有status和role字段，移除筛选条件
        // 应用筛选条件
        // if (filterStatus.value) {
        //   query = query.eq('status', filterStatus.value)
        // }

        // if (filterRole.value) {
        //   query = query.eq('role', filterRole.value)
        // }

        const { data, error, count } = await query
          .order('created_at', { ascending: false })
          .range((currentPage.value - 1) * pageSize.value, currentPage.value * pageSize.value - 1)

        if (error) throw error

        users.value = data || []
        totalCount.value = count || 0

        // 更新统计数据
        await updateStats()
      } catch (error) {
        console.error('加载用户失败:', error)
        users.value = []
      } finally {
        loading.value = false
      }
    }

    const updateStats = async () => {
      try {
        const { data, error } = await supabase
          .from('users')
          .select('*')

        if (error) throw error

        // 由于数据库中没有status字段，默认所有用户都为活跃状态
        const totalUsers = data?.length || 0
        stats.value = {
          totalUsers: totalUsers,
          activeUsers: totalUsers,  // 所有用户默认活跃
          pendingUsers: 0,          // 没有待审核用户
          bannedUsers: 0           // 没有封禁用户
        }
      } catch (error) {
        console.error('更新统计数据失败:', error)
      }
    }

    const searchUsers = () => {
      currentPage.value = 1
      loadUsers()
    }

    const filterUsers = () => {
      currentPage.value = 1
      loadUsers()
    }

    const resetFilters = () => {
      searchKeyword.value = ''
      filterStatus.value = ''
      filterRole.value = ''
      currentPage.value = 1
      loadUsers()
    }

    const refreshUsers = () => {
      loadUsers()
    }

    const approveUser = async (userId) => {
      // 由于数据库中没有status字段，这个功能暂时无法实现
      alert('用户状态管理功能需要数据库支持，当前数据库结构不支持此功能')
    }

    const banUser = async (userId) => {
      // 由于数据库中没有status字段，这个功能暂时无法实现
      if (!confirm('当前数据库结构不支持用户封禁功能。是否继续？')) return
      alert('用户封禁功能需要数据库支持，当前数据库结构不支持此功能')
    }

    const unbanUser = async (userId) => {
      // 由于数据库中没有status字段，这个功能暂时无法实现
      alert('用户解封功能需要数据库支持，当前数据库结构不支持此功能')
    }

    const viewUserDetails = (user) => {
      selectedUser.value = user
      showUserModal.value = true
    }

    const closeUserModal = () => {
      showUserModal.value = false
      selectedUser.value = null
    }

    const prevPage = () => {
      if (currentPage.value > 1) {
        currentPage.value--
        loadUsers()
      }
    }

    const nextPage = () => {
      if (currentPage.value < totalPages.value) {
        currentPage.value++
        loadUsers()
      }
    }

    const goToPage = (page) => {
      currentPage.value = page
      loadUsers()
    }

    const formatDate = (dateString) => {
      if (!dateString) return '--'
      return new Date(dateString).toLocaleDateString('zh-CN')
    }

    const getStatusClass = (status) => {
      switch (status) {
        case 'active':
          return 'bg-green-100 text-green-800'
        case 'pending':
          return 'bg-yellow-100 text-yellow-800'
        case 'banned':
          return 'bg-red-100 text-red-800'
        default:
          return 'bg-gray-100 text-gray-800'
      }
    }

    const getStatusText = (status) => {
      switch (status) {
        case 'active':
          return '活跃'
        case 'pending':
          return '待审核'
        case 'banned':
          return '已封禁'
        default:
          return '未知'
      }
    }

    const getRoleClass = (role) => {
      switch (role) {
        case 'admin':
          return 'bg-purple-100 text-purple-800'
        case 'normal':
          return 'bg-blue-100 text-blue-800'
        default:
          return 'bg-gray-100 text-gray-800'
      }
    }

    const getRoleText = (role) => {
      switch (role) {
        case 'admin':
          return '管理员'
        case 'normal':
          return '普通用户'
        default:
          return '未知'
      }
    }

    // 生命周期
    onMounted(() => {
      loadUsers()
    })

    return {
      users,
      loading,
      searchKeyword,
      filterStatus,
      filterRole,
      currentPage,
      pageSize,
      totalCount,
      totalPages,
      pages,
      showUserModal,
      selectedUser,
      stats,
      
      searchUsers,
      filterUsers,
      resetFilters,
      refreshUsers,
      approveUser,
      banUser,
      unbanUser,
      viewUserDetails,
      closeUserModal,
      prevPage,
      nextPage,
      goToPage,
      formatDate,
      getStatusClass,
      getStatusText,
      getRoleClass,
      getRoleText
    }
  }
}
</script>

<style scoped>
/* 样式已通过全局CSS定义 */
</style>