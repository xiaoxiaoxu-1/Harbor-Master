<template>
  <Layout>
    <!-- 页面头部 -->
    <div class="mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h2 class="text-2xl font-bold text-text-primary">系统设置</h2>
          <nav class="flex items-center space-x-2 text-sm text-text-secondary mt-1">
            <span>首页</span>
            <i class="fas fa-chevron-right text-xs"></i>
            <span>系统设置</span>
          </nav>
        </div>
      </div>
    </div>

    <!-- 二级导航/标签页 -->
    <div class="flex space-x-4 mb-6" role="tablist">
      <button 
        @click="activeTab = 'permissions'"
        :class="['px-4 py-2 text-sm font-medium rounded-lg focus:outline-none', 
                 activeTab === 'permissions' ? 'tab-active' : 'tab-inactive']" 
        role="tab" 
        aria-controls="permissions-content">
        权限管理
      </button>
      <button 
        @click="activeTab = 'parameters'"
        :class="['px-4 py-2 text-sm font-medium rounded-lg focus:outline-none', 
                 activeTab === 'parameters' ? 'tab-active' : 'tab-inactive']" 
        role="tab" 
        aria-controls="parameters-content">
        系统参数配置
      </button>
      <button 
        @click="activeTab = 'notifications'"
        :class="['px-4 py-2 text-sm font-medium rounded-lg focus:outline-none', 
                 activeTab === 'notifications' ? 'tab-active' : 'tab-inactive']" 
        role="tab" 
        aria-controls="notifications-content">
        通知模板管理
      </button>
      <button 
        @click="activeTab = 'backup'"
        :class="['px-4 py-2 text-sm font-medium rounded-lg focus:outline-none', 
                 activeTab === 'backup' ? 'tab-active' : 'tab-inactive']" 
        role="tab" 
        aria-controls="backup-content">
        数据备份恢复
      </button>
      <button 
        @click="activeTab = 'sensitive-words'"
        :class="['px-4 py-2 text-sm font-medium rounded-lg focus:outline-none', 
                 activeTab === 'sensitive-words' ? 'tab-active' : 'tab-inactive']" 
        role="tab" 
        aria-controls="sensitive-words-content">
        敏感词管理
      </button>
    </div>

    <!-- 权限管理内容 -->
    <div v-show="activeTab === 'permissions'" class="bg-white rounded-xl shadow-card p-6">
      <div class="flex items-center justify-between mb-4">
        <h3 class="text-lg font-semibold text-text-primary">管理员列表</h3>
        <button @click="showAddAdminModal" class="px-4 py-2 bg-primary text-white text-sm font-medium rounded-lg hover:bg-primary-dark">
          <i class="fas fa-plus mr-2"></i>添加管理员
        </button>
      </div>
      <div class="overflow-x-auto">
        <table class="w-full">
          <thead>
            <tr class="border-b border-gray-200">
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">用户名</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">邮箱</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">角色</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">最后登录</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="admin in adminList" :key="admin.id" class="border-b border-gray-100 hover:bg-gray-50">
              <td class="py-3 px-4">
                <div class="flex items-center space-x-3">
                  <img :src="admin.avatar" :alt="admin.username + '头像'" class="w-8 h-8 rounded-full">
                  <span class="text-sm font-medium text-text-primary">{{ admin.username }}</span>
                </div>
              </td>
              <td class="py-3 px-4 text-sm text-text-secondary">{{ admin.email }}</td>
              <td class="py-3 px-4">
                <span :class="getRoleBadgeClass(admin.role)">{{ getRoleText(admin.role) }}</span>
              </td>
              <td class="py-3 px-4 text-sm text-text-secondary">{{ admin.lastLogin }}</td>
              <td class="py-3 px-4">
                <div class="flex space-x-2">
                  <button @click="editAdmin(admin)" class="px-3 py-1 text-xs bg-blue-100 text-blue-700 rounded hover:bg-blue-200">编辑</button>
                  <button @click="deleteAdmin(admin.id)" class="px-3 py-1 text-xs bg-red-100 text-red-700 rounded hover:bg-red-200">删除</button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- 系统参数配置内容 -->
    <div v-show="activeTab === 'parameters'" class="bg-white rounded-xl shadow-card p-6">
      <h3 class="text-lg font-semibold text-text-primary mb-6">系统参数配置</h3>
      <form @submit.prevent="saveSystemParams" class="space-y-6">
        <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
          <div>
            <label for="max-users" class="block text-sm font-medium text-text-primary mb-2">最大用户数</label>
            <input 
              type="number" 
              id="max-users" 
              v-model="systemParams.maxUsers" 
              class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
          </div>
          <div>
            <label for="post-limit" class="block text-sm font-medium text-text-primary mb-2">每日发帖限制</label>
            <input 
              type="number" 
              id="post-limit" 
              v-model="systemParams.postLimit" 
              class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
          </div>
        </div>
        
        <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
          <div>
            <label for="comment-limit" class="block text-sm font-medium text-text-primary mb-2">每日评论限制</label>
            <input 
              type="number" 
              id="comment-limit" 
              v-model="systemParams.commentLimit" 
              class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
          </div>
          <div>
            <label for="ai-chat-limit" class="block text-sm font-medium text-text-primary mb-2">AI聊天次数限制</label>
            <input 
              type="number" 
              id="ai-chat-limit" 
              v-model="systemParams.aiChatLimit" 
              class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
          </div>
        </div>
        
        <div class="space-y-4">
          <h4 class="text-md font-medium text-text-primary">功能开关</h4>
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div class="flex items-center justify-between">
              <span class="text-sm text-text-primary">匿名发帖功能</span>
              <label class="switch">
                <input type="checkbox" v-model="systemParams.anonymousPosting">
                <span class="slider"></span>
              </label>
            </div>
            <div class="flex items-center justify-between">
              <span class="text-sm text-text-primary">AI伴侣功能</span>
              <label class="switch">
                <input type="checkbox" v-model="systemParams.aiCompanion">
                <span class="slider"></span>
              </label>
            </div>
            <div class="flex items-center justify-between">
              <span class="text-sm text-text-primary">内容审核功能</span>
              <label class="switch">
                <input type="checkbox" v-model="systemParams.contentReview">
                <span class="slider"></span>
              </label>
            </div>
            <div class="flex items-center justify-between">
              <span class="text-sm text-text-primary">用户注册审核</span>
              <label class="switch">
                <input type="checkbox" v-model="systemParams.userRegistrationReview">
                <span class="slider"></span>
              </label>
            </div>
          </div>
        </div>
        
        <div class="flex justify-end space-x-3 pt-4">
          <button type="button" @click="resetParams" class="px-4 py-2 border border-gray-300 text-text-secondary rounded-lg hover:bg-gray-50">
            重置
          </button>
          <button type="submit" class="px-4 py-2 bg-primary text-white rounded-lg hover:bg-primary-dark">
            保存设置
          </button>
        </div>
      </form>
    </div>

    <!-- 通知模板管理内容 -->
    <div v-show="activeTab === 'notifications'" class="bg-white rounded-xl shadow-card p-6">
      <div class="flex items-center justify-between mb-4">
        <h3 class="text-lg font-semibold text-text-primary">通知模板列表</h3>
        <button @click="showAddNotificationModal" class="px-4 py-2 bg-primary text-white text-sm font-medium rounded-lg hover:bg-primary-dark">
          <i class="fas fa-plus mr-2"></i>添加模板
        </button>
      </div>
      <div class="overflow-x-auto">
        <table class="w-full">
          <thead>
            <tr class="border-b border-gray-200">
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">模板名称</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">模板类型</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">状态</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">更新时间</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="template in notificationTemplates" :key="template.id" class="border-b border-gray-100 hover:bg-gray-50">
              <td class="py-3 px-4 text-sm font-medium text-text-primary">{{ template.name }}</td>
              <td class="py-3 px-4 text-sm text-text-secondary">{{ template.type }}</td>
              <td class="py-3 px-4">
                <span :class="template.status === '启用' ? 'px-2 py-1 bg-green-100 text-green-700 text-xs rounded-full' : 'px-2 py-1 bg-yellow-100 text-yellow-700 text-xs rounded-full'">
                  {{ template.status }}
                </span>
              </td>
              <td class="py-3 px-4 text-sm text-text-secondary">{{ template.updateTime }}</td>
              <td class="py-3 px-4">
                <div class="flex space-x-2">
                  <button @click="editNotification(template)" class="px-3 py-1 text-xs bg-blue-100 text-blue-700 rounded hover:bg-blue-200">编辑</button>
                  <button @click="deleteNotification(template.id)" class="px-3 py-1 text-xs bg-red-100 text-red-700 rounded hover:bg-red-200">删除</button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- 数据备份恢复内容 -->
    <div v-show="activeTab === 'backup'" class="bg-white rounded-xl shadow-card p-6">
      <div class="flex items-center justify-between mb-6">
        <h3 class="text-lg font-semibold text-text-primary">数据备份管理</h3>
        <button @click="manualBackup" class="px-4 py-2 bg-primary text-white text-sm font-medium rounded-lg hover:bg-primary-dark">
          <i class="fas fa-database mr-2"></i>手动备份
        </button>
      </div>
      
      <div class="mb-6">
        <h4 class="text-md font-medium text-text-primary mb-3">备份设置</h4>
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div>
            <label class="block text-sm font-medium text-text-primary mb-2">自动备份频率</label>
            <select v-model="backupSettings.frequency" class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
              <option value="daily">每日</option>
              <option value="weekly">每周</option>
              <option value="monthly">每月</option>
            </select>
          </div>
          <div>
            <label class="block text-sm font-medium text-text-primary mb-2">备份保留数量</label>
            <input 
              type="number" 
              v-model="backupSettings.retention" 
              class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
          </div>
          <div>
            <label class="block text-sm font-medium text-text-primary mb-2">备份存储位置</label>
            <select v-model="backupSettings.location" class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
              <option value="local">本地存储</option>
              <option value="cloud">云端存储</option>
              <option value="both">本地+云端</option>
            </select>
          </div>
        </div>
      </div>
      
      <div>
        <h4 class="text-md font-medium text-text-primary mb-3">备份历史</h4>
        <div class="overflow-x-auto">
          <table class="w-full">
            <thead>
              <tr class="border-b border-gray-200">
                <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">备份时间</th>
                <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">备份类型</th>
                <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">文件大小</th>
                <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">状态</th>
                <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">操作</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="backup in backupList" :key="backup.id" class="border-b border-gray-100 hover:bg-gray-50">
                <td class="py-3 px-4 text-sm text-text-primary">{{ backup.time }}</td>
                <td class="py-3 px-4 text-sm text-text-secondary">{{ backup.type }}</td>
                <td class="py-3 px-4 text-sm text-text-secondary">{{ backup.size }}</td>
                <td class="py-3 px-4">
                  <span class="px-2 py-1 bg-green-100 text-green-700 text-xs rounded-full">{{ backup.status }}</span>
                </td>
                <td class="py-3 px-4">
                  <div class="flex space-x-2">
                    <button @click="downloadBackup(backup.id)" class="px-3 py-1 text-xs bg-blue-100 text-blue-700 rounded hover:bg-blue-200">下载</button>
                    <button @click="restoreBackup(backup.id)" class="px-3 py-1 text-xs bg-warning bg-opacity-10 text-warning rounded hover:bg-warning hover:text-white">恢复</button>
                  </div>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>

    <!-- 敏感词管理内容 -->
    <div v-show="activeTab === 'sensitive-words'" class="bg-white rounded-xl shadow-card p-6">
      <div class="flex items-center justify-between mb-4">
        <h3 class="text-lg font-semibold text-text-primary">敏感词管理</h3>
        <div class="flex space-x-3">
          <button @click="showAddSensitiveWordModal" class="px-4 py-2 bg-primary text-white text-sm font-medium rounded-lg hover:bg-primary-dark">
            <i class="fas fa-plus mr-2"></i>添加敏感词
          </button>
          <button @click="importSensitiveWords" class="px-4 py-2 border border-gray-300 text-text-secondary text-sm font-medium rounded-lg hover:bg-gray-50">
            <i class="fas fa-upload mr-2"></i>批量导入
          </button>
          <button @click="exportSensitiveWords" class="px-4 py-2 border border-gray-300 text-text-secondary text-sm font-medium rounded-lg hover:bg-gray-50">
            <i class="fas fa-download mr-2"></i>批量导出
          </button>
        </div>
      </div>
      
      <div class="mb-4">
        <div class="flex space-x-3">
          <input 
            type="text" 
            v-model="sensitiveWordSearch" 
            @keyup.enter="searchSensitiveWords"
            placeholder="搜索敏感词..." 
            class="flex-1 px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
          <select v-model="sensitiveWordTypeFilter" class="px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
            <option value="">全部类型</option>
            <option value="political">政治</option>
            <option value="pornographic">色情</option>
            <option value="abusive">辱骂</option>
            <option value="violent">暴力</option>
            <option value="spam">垃圾信息</option>
          </select>
          <button @click="searchSensitiveWords" class="px-4 py-2 bg-primary text-white rounded-lg hover:bg-primary-dark">
            <i class="fas fa-search"></i>
          </button>
          <button @click="resetSensitiveWordsSearch" class="px-4 py-2 border border-gray-300 text-text-secondary rounded-lg hover:bg-gray-50">
            <i class="fas fa-times"></i>
          </button>
        </div>
      </div>
      
      <div class="overflow-x-auto">
        <table class="w-full">
          <thead>
            <tr class="border-b border-gray-200">
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">敏感词</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">类型</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">操作</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">添加时间</th>
              <th class="text-left py-3 px-4 text-sm font-medium text-text-secondary">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="word in filteredSensitiveWords" :key="word.id" class="border-b border-gray-100 hover:bg-gray-50">
              <td class="py-3 px-4 text-sm font-medium text-text-primary">{{ word.word }}</td>
              <td class="py-3 px-4">
                <span :class="getSensitiveWordTypeClass(word.type)">{{ getSensitiveWordTypeText(word.type) }}</span>
              </td>
              <td class="py-3 px-4 text-sm text-text-secondary">{{ word.action }}</td>
              <td class="py-3 px-4 text-sm text-text-secondary">{{ word.addTime }}</td>
              <td class="py-3 px-4">
                <div class="flex space-x-2">
                  <button @click="editSensitiveWord(word)" class="px-3 py-1 text-xs bg-blue-100 text-blue-700 rounded hover:bg-blue-200">编辑</button>
                  <button @click="deleteSensitiveWord(word.id)" class="px-3 py-1 text-xs bg-red-100 text-red-700 rounded hover:bg-red-200">删除</button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- 添加管理员弹窗 -->
    <div v-if="showAddAdmin" class="fixed inset-0 z-50">
      <div class="modal-backdrop fixed inset-0" @click="closeAddAdminModal"></div>
      <div class="fixed inset-0 flex items-center justify-center p-4">
        <div class="bg-white rounded-xl shadow-xl max-w-md w-full">
          <div class="p-6">
            <div class="flex items-center justify-between mb-4">
              <h3 class="text-lg font-semibold text-text-primary">添加管理员</h3>
              <button @click="closeAddAdminModal" class="p-1 rounded-lg hover:bg-gray-100">
                <i class="fas fa-times text-gray-400"></i>
              </button>
            </div>
            <form @submit.prevent="addAdmin" class="space-y-4">
              <div>
                <label for="admin-username" class="block text-sm font-medium text-text-primary mb-2">用户名</label>
                <input 
                  type="text" 
                  id="admin-username" 
                  v-model="newAdmin.username" 
                  required
                  class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
              </div>
              <div>
                <label for="admin-email" class="block text-sm font-medium text-text-primary mb-2">邮箱</label>
                <input 
                  type="email" 
                  id="admin-email" 
                  v-model="newAdmin.email" 
                  required
                  class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
              </div>
              <div>
                <label for="admin-role" class="block text-sm font-medium text-text-primary mb-2">角色</label>
                <select 
                  id="admin-role" 
                  v-model="newAdmin.role" 
                  required
                  class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
                  <option value="">请选择角色</option>
                  <option value="super_admin">超级管理员</option>
                  <option value="content_admin">资料库管理员</option>
                  <option value="data_analyst">数据分析员</option>
                </select>
              </div>
              <div class="flex space-x-3 pt-4">
                <button type="button" @click="closeAddAdminModal" class="flex-1 px-4 py-2 border border-gray-300 text-text-secondary rounded-lg hover:bg-gray-50">
                  取消
                </button>
                <button type="submit" class="flex-1 px-4 py-2 bg-primary text-white rounded-lg hover:bg-primary-dark">
                  添加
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
import { ref, computed, onMounted } from 'vue'
import Layout from '../components/Layout.vue'
import { supabase } from '../utils/supabase'

export default {
  name: 'SystemSettings',
  components: {
    Layout
  },
  setup() {
    // 响应式数据
    const activeTab = ref('permissions')
    const showAddAdmin = ref(false)
    const sensitiveWordSearch = ref('')
    const sensitiveWordTypeFilter = ref('')

    // 管理员列表
    const adminList = ref([
      {
        id: 'admin1',
        username: 'admin',
        email: 'admin@example.com',
        role: 'super_admin',
        lastLogin: '2024-01-15 14:30',
        avatar: 'https://s.coze.cn/image/X4aURPVaMJM/'
      },
      {
        id: 'admin2',
        username: 'content_moderator',
        email: 'moderator@example.com',
        role: 'content_admin',
        lastLogin: '2024-01-15 13:45',
        avatar: 'https://s.coze.cn/image/awJhgzVoocA/'
      },
      {
        id: 'admin3',
        username: 'data_analyst',
        email: 'analyst@example.com',
        role: 'data_analyst',
        lastLogin: '2024-01-15 12:20',
        avatar: 'https://s.coze.cn/image/SGjdtN-CIww/'
      }
    ])

    // 新管理员表单
    const newAdmin = ref({
      username: '',
      email: '',
      role: ''
    })

    // 系统参数
    const systemParams = ref({
      maxUsers: 5000,
      postLimit: 10,
      commentLimit: 20,
      aiChatLimit: 50,
      anonymousPosting: true,
      aiCompanion: true,
      contentReview: true,
      userRegistrationReview: true
    })

    // 通知模板
    const notificationTemplates = ref([])

    // 备份设置
    const backupSettings = ref({
      frequency: 'weekly',
      retention: 30,
      location: 'cloud'
    })

    // 备份列表
    const backupList = ref([])

    // 敏感词列表
    const sensitiveWords = ref([])

    // 计算属性
    const filteredSensitiveWords = computed(() => {
      let filtered = sensitiveWords.value
      
      if (sensitiveWordSearch.value) {
        filtered = filtered.filter(word => 
          word.word.includes(sensitiveWordSearch.value)
        )
      }
      
      if (sensitiveWordTypeFilter.value) {
        filtered = filtered.filter(word => 
          word.type === sensitiveWordTypeFilter.value
        )
      }
      
      return filtered
    })

    // 方法
    const getRoleText = (role) => {
      const roleMap = {
        'super_admin': '超级管理员',
        'content_admin': '资料库管理员',
        'data_analyst': '数据分析员'
      }
      return roleMap[role] || role
    }

    const getRoleBadgeClass = (role) => {
      const classMap = {
        'super_admin': 'px-2 py-1 bg-primary bg-opacity-10 text-primary text-xs rounded-full',
        'content_admin': 'px-2 py-1 bg-secondary bg-opacity-10 text-secondary text-xs rounded-full',
        'data_analyst': 'px-2 py-1 bg-tertiary bg-opacity-10 text-tertiary text-xs rounded-full'
      }
      return classMap[role] || 'px-2 py-1 bg-gray-100 text-gray-700 text-xs rounded-full'
    }

    const getSensitiveWordTypeText = (type) => {
      const typeMap = {
        'political': '政治',
        'pornographic': '色情',
        'abusive': '辱骂',
        'violent': '暴力',
        'spam': '垃圾信息'
      }
      return typeMap[type] || type
    }

    const getSensitiveWordTypeClass = (type) => {
      const classMap = {
        'political': 'px-2 py-1 bg-red-100 text-red-700 text-xs rounded-full',
        'pornographic': 'px-2 py-1 bg-pink-100 text-pink-700 text-xs rounded-full',
        'abusive': 'px-2 py-1 bg-orange-100 text-orange-700 text-xs rounded-full',
        'violent': 'px-2 py-1 bg-purple-100 text-purple-700 text-xs rounded-full',
        'spam': 'px-2 py-1 bg-yellow-100 text-yellow-700 text-xs rounded-full'
      }
      return classMap[type] || 'px-2 py-1 bg-gray-100 text-gray-700 text-xs rounded-full'
    }

    // 管理员管理
    const showAddAdminModal = () => {
      showAddAdmin.value = true
    }

    const closeAddAdminModal = () => {
      showAddAdmin.value = false
      newAdmin.value = {
        username: '',
        email: '',
        role: ''
      }
    }

    const addAdmin = () => {
      const admin = {
        id: `admin${Date.now()}`,
        ...newAdmin.value,
        lastLogin: new Date().toLocaleString(),
        avatar: `https://s.coze.cn/image/default${Math.random()}/`
      }
      adminList.value.push(admin)
      closeAddAdminModal()
    }

    const editAdmin = (admin) => {
      // 编辑管理员逻辑
      console.log('编辑管理员:', admin)
    }

    const deleteAdmin = (adminId) => {
      if (confirm('确定要删除此管理员吗？')) {
        adminList.value = adminList.value.filter(admin => admin.id !== adminId)
      }
    }

    // 系统参数管理
    const saveSystemParams = () => {
      // 保存系统参数逻辑
      console.log('保存系统参数:', systemParams.value)
      alert('系统参数已保存')
    }

    const resetParams = () => {
      systemParams.value = {
        maxUsers: 5000,
        postLimit: 10,
        commentLimit: 20,
        aiChatLimit: 50,
        anonymousPosting: true,
        aiCompanion: true,
        contentReview: true,
        userRegistrationReview: true
      }
    }

    // 通知模板管理
    const showAddNotificationModal = () => {
      console.log('显示添加通知模板弹窗')
    }

    const editNotification = (template) => {
      console.log('编辑通知模板:', template)
    }

    const deleteNotification = (templateId) => {
      if (confirm('确定要删除此通知模板吗？')) {
        notificationTemplates.value = notificationTemplates.value.filter(template => template.id !== templateId)
      }
    }

    // 备份管理
    const manualBackup = () => {
      const backup = {
        id: `backup${Date.now()}`,
        time: new Date().toLocaleString(),
        type: '手动备份',
        size: Math.floor(Math.random() * 100 + 200) + ' MB',
        status: '成功'
      }
      backupList.value.unshift(backup)
      alert('手动备份已完成')
    }

    const downloadBackup = (backupId) => {
      console.log('下载备份:', backupId)
    }

    const restoreBackup = (backupId) => {
      if (confirm('确定要恢复此备份吗？此操作不可撤销。')) {
        console.log('恢复备份:', backupId)
      }
    }

    // 敏感词管理
    const showAddSensitiveWordModal = () => {
      console.log('显示添加敏感词弹窗')
    }

    const searchSensitiveWords = () => {
      console.log('搜索敏感词:', sensitiveWordSearch.value)
    }

    const resetSensitiveWordsSearch = () => {
      sensitiveWordSearch.value = ''
      sensitiveWordTypeFilter.value = ''
    }

    const importSensitiveWords = () => {
      console.log('导入敏感词')
    }

    const exportSensitiveWords = () => {
      console.log('导出敏感词')
    }

    const editSensitiveWord = (word) => {
      console.log('编辑敏感词:', word)
    }

    const deleteSensitiveWord = (wordId) => {
      if (confirm('确定要删除此敏感词吗？')) {
        sensitiveWords.value = sensitiveWords.value.filter(word => word.id !== wordId)
      }
    }

    // 数据获取方法
    const fetchNotificationTemplates = async () => {
      try {
        const { data, error } = await supabase
          .from('notification_templates')
          .select('*')
          .order('created_at', { ascending: false })
        
        if (error && error.code !== 'PGRST116') {
          throw error
        }
        
        notificationTemplates.value = data ? data.map(template => ({
          id: template.id,
          name: template.name,
          type: getTemplateTypeText(template.template_type),
          status: template.is_active ? '启用' : '禁用',
          updateTime: new Date(template.updated_at).toLocaleString()
        })) : []
      } catch (error) {
        console.error('获取通知模板失败:', error)
        notificationTemplates.value = []
      }
    }

    const fetchSensitiveWords = async () => {
      try {
        const { data, error } = await supabase
          .from('sensitive_words')
          .select('*')
          .eq('is_active', true)
          .order('created_at', { ascending: false })
        
        if (error && error.code !== 'PGRST116') {
          throw error
        }
        
        sensitiveWords.value = data ? data.map(word => ({
          id: word.id,
          word: word.word,
          type: word.word_type,
          action: getActionTypeText(word.action_type),
          addTime: new Date(word.created_at).toLocaleString()
        })) : []
      } catch (error) {
        console.error('获取敏感词失败:', error)
        sensitiveWords.value = []
      }
    }

    const fetchBackupRecords = async () => {
      try {
        const { data, error } = await supabase
          .from('backup_records')
          .select('*')
          .order('created_at', { ascending: false })
          .limit(20)
        
        if (error && error.code !== 'PGRST116') {
          throw error
        }
        
        backupList.value = data ? data.map(backup => ({
          id: backup.id,
          time: new Date(backup.created_at).toLocaleString(),
          type: getBackupTypeText(backup.backup_type),
          size: backup.backup_size ? formatFileSize(backup.backup_size) : 'N/A',
          status: getBackupStatusText(backup.status)
        })) : []
      } catch (error) {
        console.error('获取备份记录失败:', error)
        backupList.value = []
      }
    }

    // 辅助函数
    const getTemplateTypeText = (type) => {
      const typeMap = {
        'email': '邮件',
        'sms': '短信',
        'push': '推送',
        'system': '系统通知'
      }
      return typeMap[type] || type
    }

    const getActionTypeText = (type) => {
      const typeMap = {
        'block': '屏蔽',
        'replace': '替换',
        'warn': '警告'
      }
      return typeMap[type] || type
    }

    const getBackupTypeText = (type) => {
      const typeMap = {
        'manual': '手动备份',
        'auto': '自动备份',
        'scheduled': '定时备份'
      }
      return typeMap[type] || type
    }

    const getBackupStatusText = (status) => {
      const statusMap = {
        'pending': '待开始',
        'in_progress': '进行中',
        'completed': '成功',
        'failed': '失败'
      }
      return statusMap[status] || status
    }

    const formatFileSize = (bytes) => {
      if (!bytes) return '0 B'
      const k = 1024
      const sizes = ['B', 'KB', 'MB', 'GB']
      const i = Math.floor(Math.log(bytes) / Math.log(k))
      return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i]
    }

    // 生命周期
    onMounted(async () => {
      console.log('系统设置页面已加载')
      await Promise.all([
        fetchNotificationTemplates(),
        fetchSensitiveWords(),
        fetchBackupRecords()
      ])
    })

    return {
      // 响应式数据
      activeTab,
      showAddAdmin,
      sensitiveWordSearch,
      sensitiveWordTypeFilter,
      adminList,
      newAdmin,
      systemParams,
      notificationTemplates,
      backupSettings,
      backupList,
      sensitiveWords,
      filteredSensitiveWords,

      // 方法
      getRoleText,
      getRoleBadgeClass,
      getSensitiveWordTypeText,
      getSensitiveWordTypeClass,
      showAddAdminModal,
      closeAddAdminModal,
      addAdmin,
      editAdmin,
      deleteAdmin,
      saveSystemParams,
      resetParams,
      showAddNotificationModal,
      editNotification,
      deleteNotification,
      manualBackup,
      downloadBackup,
      restoreBackup,
      showAddSensitiveWordModal,
      searchSensitiveWords,
      resetSensitiveWordsSearch,
      importSensitiveWords,
      exportSensitiveWords,
      editSensitiveWord,
      deleteSensitiveWord
    }
  }
}
</script>

<style scoped>
.switch {
  position: relative;
  display: inline-block;
  width: 44px;
  height: 24px;
}

.switch input {
  opacity: 0;
  width: 0;
  height: 0;
}

.slider {
  position: absolute;
  cursor: pointer;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background-color: #cbd5e1;
  transition: .4s;
  border-radius: 24px;
}

.slider:before {
  position: absolute;
  content: "";
  height: 18px;
  width: 18px;
  left: 3px;
  bottom: 3px;
  background-color: white;
  transition: .4s;
  border-radius: 50%;
}

input:checked + .slider {
  background-color: #6366f1;
}

input:checked + .slider:before {
  transform: translateX(20px);
}

.modal-backdrop {
  background-color: rgba(0, 0, 0, 0.5);
}

.tab-active {
  background-color: #6366f1;
  color: white;
}

.tab-inactive {
  background-color: #f3f4f6;
  color: #6b7280;
}

.tab-inactive:hover {
  background-color: #e5e7eb;
  color: #374151;
}
</style>