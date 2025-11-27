<template>
  <Layout>
    <!-- 页面头部 -->
    <div class="mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h2 class="text-2xl font-bold text-text-primary">内容审核</h2>
          <nav class="flex items-center space-x-2 text-sm text-text-secondary mt-1">
            <span>首页</span>
            <i class="fas fa-chevron-right text-xs"></i>
            <span>内容审核</span>
          </nav>
        </div>
        <div class="flex items-center space-x-3">
          <button class="px-4 py-2 bg-primary text-white rounded-lg text-sm font-medium hover:bg-primary-dark">
            <i class="fas fa-filter mr-2"></i>批量审核
          </button>
        </div>
      </div>
    </div>

    <!-- 统计卡片 -->
    <div class="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm text-gray-600">待审核帖子</p>
            <p class="text-2xl font-bold text-gray-900">{{ stats.pendingPosts }}</p>
          </div>
          <div class="w-12 h-12 bg-yellow-100 rounded-lg flex items-center justify-center">
            <i class="fas fa-clock text-yellow-600"></i>
          </div>
        </div>
      </div>
      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm text-gray-600">今日已审核</p>
            <p class="text-2xl font-bold text-gray-900">{{ stats.todayReviewed }}</p>
          </div>
          <div class="w-12 h-12 bg-green-100 rounded-lg flex items-center justify-center">
            <i class="fas fa-check-circle text-green-600"></i>
          </div>
        </div>
      </div>
      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm text-gray-600">待审核文章</p>
            <p class="text-2xl font-bold text-gray-900">{{ stats.pendingArticles }}</p>
          </div>
          <div class="w-12 h-12 bg-blue-100 rounded-lg flex items-center justify-center">
            <i class="fas fa-file-alt text-blue-600"></i>
          </div>
        </div>
      </div>
      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm text-gray-600">待处理举报</p>
            <p class="text-2xl font-bold text-gray-900">{{ stats.pendingReports }}</p>
          </div>
          <div class="w-12 h-12 bg-red-100 rounded-lg flex items-center justify-center">
            <i class="fas fa-exclamation-triangle text-red-600"></i>
          </div>
        </div>
      </div>
    </div>

    <!-- 选项卡 -->
    <div class="bg-white rounded-xl shadow-card mb-6">
      <div class="border-b border-gray-200">
        <nav class="-mb-px flex space-x-8 px-6">
          <button 
            @click="activeTab = 'pending'"
            :class="[activeTab === 'pending' ? 'border-b-2 border-primary text-primary' : 'border-b-2 border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300']"
            class="px-1 py-4 text-sm font-medium focus:outline-none"
          >
            待审核帖子
          </button>
          <button 
            @click="activeTab = 'reviewed'"
            :class="[activeTab === 'reviewed' ? 'border-b-2 border-primary text-primary' : 'border-b-2 border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300']"
            class="px-1 py-4 text-sm font-medium focus:outline-none"
          >
            已审核帖子
          </button>
          <button 
            @click="activeTab = 'reports'"
            :class="[activeTab === 'reports' ? 'border-b-2 border-primary text-primary' : 'border-b-2 border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300']"
            class="px-1 py-4 text-sm font-medium focus:outline-none"
          >
            用户举报
          </button>
          <button 
            @click="activeTab = 'knowledge'"
            :class="[activeTab === 'knowledge' ? 'border-b-2 border-primary text-primary' : 'border-b-2 border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300']"
            class="px-1 py-4 text-sm font-medium focus:outline-none"
          >
            知识文章
          </button>
        </nav>
      </div>
    </div>

    <!-- 筛选和搜索 -->
    <div v-if="activeTab !== 'reports'" class="bg-white rounded-xl shadow-card p-4 mb-6">
      <div class="flex flex-wrap items-center gap-4">
        <div class="flex-1 min-w-[300px]">
          <input 
            type="text" 
            v-model="searchTerm" 
            @input="debouncedSearch"
            placeholder="搜索内容、用户..." 
            class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent"
          >
        </div>
        <select v-model="emotionFilter" @change="filterData" class="px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
          <option value="">全部情绪</option>
          <option value="开心">开心</option>
          <option value="悲伤">悲伤</option>
          <option value="焦虑">焦虑</option>
          <option value="愤怒">愤怒</option>
          <option value="平静">平静</option>
        </select>
        <select v-if="activeTab === 'knowledge'" v-model="categoryFilter" @change="filterData" class="px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
          <option value="">全部分类</option>
          <option value="情绪管理">情绪管理</option>
          <option value="人际关系">人际关系</option>
          <option value="心理健康">心理健康</option>
          <option value="个人成长">个人成长</option>
        </select>
        <select v-model="dateFilter" @change="filterData" class="px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent">
          <option value="">全部时间</option>
          <option value="today">今天</option>
          <option value="week">本周</option>
          <option value="month">本月</option>
        </select>
      </div>
    </div>

    <!-- 加载状态 -->
    <div v-if="loading" class="flex justify-center py-8">
      <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
    </div>

    <!-- 待审核内容列表 -->
    <div v-else-if="activeTab === 'pending'" class="space-y-4">
      <div v-if="filteredPendingPosts.length === 0" class="bg-white rounded-xl shadow-card p-8 text-center">
        <i class="fas fa-check-circle text-4xl text-green-500 mb-4"></i>
        <p class="text-gray-600">暂无待审核内容</p>
      </div>
      <div v-for="post in filteredPendingPosts" :key="post.id" class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-start justify-between mb-4">
          <div class="flex items-center space-x-3">
            <img :src="post.user_avatar || 'https://s.coze.cn/image/asCDH41bcpc/'" :alt="post.user_id" class="w-8 h-8 rounded-full">
            <div>
              <div class="text-sm font-medium text-gray-900">{{ post.username || '匿名用户' }}</div>
              <div class="text-xs text-gray-500">{{ formatTime(post.created_at) }}</div>
            </div>
          </div>
          <div class="flex items-center space-x-2">
            <span class="px-2 py-1 bg-yellow-100 text-yellow-800 text-xs rounded-full">待审核</span>
            <span v-if="post.mood" class="text-xs text-gray-500">{{ post.mood }}</span>
          </div>
        </div>
        
        <div class="mb-4">
          <p class="text-gray-700">{{ post.content }}</p>
          <div v-if="post.images && post.images.length > 0" class="mt-3 grid grid-cols-3 gap-2">
            <img v-for="(img, index) in post.images" :key="index" :src="img" class="w-full h-24 object-cover rounded-lg cursor-pointer" @click="previewImage(img)">
          </div>
        </div>
        
        <div class="flex items-center justify-between">
          <div class="flex items-center space-x-4 text-sm text-gray-500">
            <span><i class="fas fa-heart mr-1"></i> {{ post.like_count || 0 }}</span>
            <span><i class="fas fa-comment mr-1"></i> {{ post.comment_count || 0 }}</span>
            <span><i class="fas fa-eye mr-1"></i> {{ post.view_count || 0 }}</span>
          </div>
          <div class="flex items-center space-x-2">
            <button @click="approvePost(post.id)" class="px-4 py-2 bg-green-500 text-white text-sm rounded-lg hover:bg-green-600">
              通过
            </button>
            <button @click="rejectPost(post.id)" class="px-4 py-2 bg-red-500 text-white text-sm rounded-lg hover:bg-red-600">
              拒绝
            </button>
            <button @click="viewPostDetail(post)" class="px-4 py-2 bg-gray-200 text-gray-700 text-sm rounded-lg hover:bg-gray-300">
              查看详情
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- 已审核内容列表 -->
    <div v-else-if="activeTab === 'reviewed'" class="space-y-4">
      <div v-if="filteredReviewedPosts.length === 0" class="bg-white rounded-xl shadow-card p-8 text-center">
        <i class="fas fa-history text-4xl text-gray-400 mb-4"></i>
        <p class="text-gray-600">暂无已审核内容</p>
      </div>
      <div v-for="post in filteredReviewedPosts" :key="post.id" class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-start justify-between mb-4">
          <div class="flex items-center space-x-3">
            <img :src="post.user_avatar || 'https://s.coze.cn/image/asCDH41bcpc/'" :alt="post.username" class="w-8 h-8 rounded-full">
            <div>
              <div class="text-sm font-medium text-gray-900">{{ post.username || '匿名用户' }}</div>
              <div class="text-xs text-gray-500">{{ formatTime(post.created_at) }}</div>
            </div>
          </div>
          <div class="flex items-center space-x-2">
            <span :class="[post.status === 'approved' ? 'bg-green-100 text-green-800' : 'bg-red-100 text-red-800']" class="px-2 py-1 text-xs rounded-full">
              {{ post.status === 'approved' ? '已通过' : '已拒绝' }}
            </span>
            <span v-if="post.emotion" class="text-xs text-gray-500">{{ post.emotion }}</span>
          </div>
        </div>
        
        <div class="mb-4">
          <p class="text-gray-700">{{ post.content }}</p>
        </div>
        
        <div class="flex items-center justify-between">
          <div class="flex items-center space-x-4 text-sm text-gray-500">
            <span><i class="fas fa-heart mr-1"></i> {{ post.like_count || 0 }}</span>
            <span><i class="fas fa-comment mr-1"></i> {{ post.comment_count || 0 }}</span>
            <span><i class="fas fa-eye mr-1"></i> {{ post.view_count || 0 }}</span>
          </div>
          <div class="text-sm text-gray-500">
            审核时间: {{ formatTime(post.updated_at) }}
          </div>
        </div>
      </div>
    </div>

    <!-- 用户举报列表 -->
    <div v-else-if="activeTab === 'reports'" class="space-y-4">
      <div v-if="userReports.length === 0" class="bg-white rounded-xl shadow-card p-8 text-center">
        <i class="fas fa-shield-alt text-4xl text-green-500 mb-4"></i>
        <p class="text-gray-600">暂无用户举报</p>
      </div>
      <div v-for="report in userReports" :key="report.id" class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-start justify-between mb-4">
          <div class="flex items-center space-x-3">
            <img :src="report.reporter_avatar || 'https://s.coze.cn/image/asCDH41bcpc/'" :alt="report.reporter_name" class="w-8 h-8 rounded-full">
            <div>
              <div class="text-sm font-medium text-gray-900">{{ report.reporter_name || '匿名用户' }}</div>
              <div class="text-xs text-gray-500">举报时间: {{ formatTime(report.created_at) }}</div>
            </div>
          </div>
          <span class="px-2 py-1 bg-blue-100 text-blue-800 text-xs rounded-full">待处理</span>
        </div>
        
        <div class="mb-4">
          <p class="text-sm text-gray-600 mb-2">举报内容:</p>
          <p class="text-gray-700">{{ report.reason || '该用户发表了不当内容' }}</p>
        </div>
        
        <div class="flex items-center justify-between">
          <div class="text-sm text-gray-600">
            被举报内容: {{ report.target_type === 'post' ? '树洞帖子' : '知识文章' }}
          </div>
          <div class="flex items-center space-x-2">
            <button @click="handleReport(report.id, 'approved')" class="px-3 py-1 bg-green-500 text-white text-xs rounded-lg hover:bg-green-600">
              处理举报
            </button>
            <button @click="handleReport(report.id, 'rejected')" class="px-3 py-1 bg-gray-200 text-gray-700 text-xs rounded-lg hover:bg-gray-300">
              忽略
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- 知识文章列表 -->
    <div v-else-if="activeTab === 'knowledge'" class="space-y-4">
      <div v-if="filteredKnowledgeArticles.length === 0" class="bg-white rounded-xl shadow-card p-8 text-center">
        <i class="fas fa-book text-4xl text-gray-400 mb-4"></i>
        <p class="text-gray-600">暂无知识文章</p>
      </div>
      <div v-for="article in filteredKnowledgeArticles" :key="article.id" class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-start justify-between mb-4">
          <div class="flex-1">
            <h3 class="text-lg font-semibold text-gray-900 mb-2">{{ article.title }}</h3>
            <div class="flex items-center space-x-4 text-sm text-gray-500">
              <span>作者: {{ article.author || '管理员' }}</span>
              <span>发布时间: {{ formatTime(article.created_at) }}</span>
              <span>分类: {{ article.category || '心理健康' }}</span>
            </div>
          </div>
          <span :class="[article.is_published ? 'bg-green-100 text-green-800' : 'bg-yellow-100 text-yellow-800']" class="px-2 py-1 text-xs rounded-full">
            {{ article.is_published ? '已发布' : '待审核' }}
          </span>
        </div>
        
        <div class="mb-4">
          <p class="text-gray-700 line-clamp-3">{{ article.content }}</p>
        </div>
        
        <div class="flex items-center justify-between">
          <div class="flex items-center space-x-4 text-sm text-gray-500">
            <span><i class="fas fa-eye mr-1"></i> {{ article.view_count || 0 }}</span>
            <span><i class="fas fa-thumbs-up mr-1"></i> {{ article.like_count || 0 }}</span>
            <span><i class="fas fa-comment mr-1"></i> {{ article.comment_count || 0 }}</span>
          </div>
          <div class="flex items-center space-x-2">
            <button v-if="!article.is_published" @click="approveKnowledge(article.id)" class="px-3 py-1 bg-green-500 text-white text-xs rounded-lg hover:bg-green-600">
              审核通过
            </button>
            <button @click="viewKnowledge(article)" class="px-3 py-1 bg-primary text-white text-xs rounded-lg hover:bg-primary-dark">
              查看详情
            </button>
          </div>
        </div>
      </div>
    </div>
  </Layout>
</template>

<script>
import { ref, computed, onMounted, watch } from 'vue'
import Layout from '../components/Layout.vue'
import { supabase } from '../utils/supabase'

export default {
  name: 'ContentReview',
  components: {
    Layout
  },
  setup() {
    // 响应式数据
    const activeTab = ref('pending')
    const loading = ref(true)
    const searchTerm = ref('')
    const emotionFilter = ref('')
    const categoryFilter = ref('')
    const dateFilter = ref('')

    // 数据列表
    const pendingPosts = ref([])
    const reviewedPosts = ref([])
    const userReports = ref([])
    const knowledgeArticles = ref([])

    // 统计数据
    const stats = ref({
      pendingPosts: 0,
      todayReviewed: 0,
      pendingArticles: 0,
      pendingReports: 0
    })

    // 防抖函数
    const debounce = (func, wait) => {
      let timeout
      return function executedFunction(...args) {
        const later = () => {
          clearTimeout(timeout)
          func(...args)
        }
        clearTimeout(timeout)
        timeout = setTimeout(later, wait)
      }
    }

    // 防抖搜索
    const debouncedSearch = debounce(() => {
      filterData()
    }, 300)

    // 计算属性
    const filteredPendingPosts = computed(() => {
      let filtered = pendingPosts.value
      
      if (searchTerm.value) {
        filtered = filtered.filter(post => 
          post.content?.toLowerCase().includes(searchTerm.value.toLowerCase()) ||
          post.user_id?.toLowerCase().includes(searchTerm.value.toLowerCase())
        )
      }
      
      if (emotionFilter.value) {
        filtered = filtered.filter(post => post.mood === emotionFilter.value)
      }
      
      if (dateFilter.value) {
        const now = new Date()
        filtered = filtered.filter(post => {
          const postDate = new Date(post.created_at)
          switch (dateFilter.value) {
            case 'today':
              return postDate.toDateString() === now.toDateString()
            case 'week':
              const weekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000)
              return postDate >= weekAgo
            case 'month':
              const monthAgo = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000)
              return postDate >= monthAgo
            default:
              return true
          }
        })
      }
      
      return filtered
    })

    const filteredReviewedPosts = computed(() => {
      let filtered = reviewedPosts.value
      
      if (searchTerm.value) {
        filtered = filtered.filter(post => 
          post.content?.toLowerCase().includes(searchTerm.value.toLowerCase()) ||
          post.user_id?.toLowerCase().includes(searchTerm.value.toLowerCase())
        )
      }
      
      if (emotionFilter.value) {
        filtered = filtered.filter(post => post.mood === emotionFilter.value)
      }
      
      return filtered
    })

    const filteredKnowledgeArticles = computed(() => {
      let filtered = knowledgeArticles.value
      
      if (searchTerm.value) {
        filtered = filtered.filter(article => 
          article.title?.toLowerCase().includes(searchTerm.value.toLowerCase()) ||
          article.content?.toLowerCase().includes(searchTerm.value.toLowerCase())
        )
      }
      
      if (categoryFilter.value) {
        filtered = filtered.filter(article => article.category === categoryFilter.value)
      }
      
      return filtered
    })

    // 数据获取方法
    const fetchPendingPosts = async () => {
      try {
        loading.value = true
        // 获取待审核的帖子（使用新的审核字段）
        const { data, error } = await supabase
          .from('treehole_posts')
          .select('*')
          .or('audit_status.is.null,audit_status.eq.pending')
          .order('created_at', { ascending: false })
          .limit(50)

        if (error) throw error
        pendingPosts.value = data || []
      } catch (error) {
        console.error('获取待审核帖子失败:', error)
        pendingPosts.value = []
      } finally {
        loading.value = false
      }
    }

    const fetchReviewedPosts = async () => {
      try {
        // 获取已审核的帖子
        const { data, error } = await supabase
          .from('treehole_posts')
          .select('*')
          .in('audit_status', ['approved', 'rejected'])
          .order('audit_time', { ascending: false })
          .limit(50)

        if (error) throw error
        reviewedPosts.value = data || []
      } catch (error) {
        console.error('获取已审核帖子失败:', error)
        reviewedPosts.value = []
      }
    }

    const fetchUserReports = async () => {
      try {
        // 获取举报数据
        const { data, error } = await supabase
          .from('reports')
          .select('*')
          .eq('target_type', 'post')
          .in('status', ['pending', 'reviewing'])
          .order('created_at', { ascending: false })
          .limit(20)

        if (error && error.code !== 'PGRST116') {
          throw error
        }
        
        userReports.value = data || []
      } catch (error) {
        console.error('获取用户举报失败:', error)
        userReports.value = []
      }
    }

    const fetchKnowledgeArticles = async () => {
      try {
        const { data, error } = await supabase
          .from('knowledge_articles')
          .select('*')
          .order('created_at', { ascending: false })

        if (error) throw error
        knowledgeArticles.value = data || []
      } catch (error) {
        console.error('获取知识文章失败:', error)
        knowledgeArticles.value = []
      }
    }

    const fetchStats = async () => {
      try {
        // 获取帖子总数作为待审核数量
        const { count: pendingCount } = await supabase
          .from('treehole_posts')
          .select('*', { count: 'exact', head: true })

        // 获取今日帖子数作为今日审核数
        const today = new Date()
        const todayStart = new Date(today.getFullYear(), today.getMonth(), today.getDate()).toISOString()
        const { count: todayCount } = await supabase
          .from('treehole_posts')
          .select('*', { count: 'exact', head: true })
          .gte('created_at', todayStart)

        // 获取待审核文章数
        const { count: pendingArticlesCount, error: articlesError } = await supabase
          .from('knowledge_articles')
          .select('*', { count: 'exact', head: true })
          .eq('is_published', false)

        stats.value = {
          pendingPosts: pendingCount || 0,
          todayReviewed: todayCount || 0,
          pendingArticles: articlesError ? 0 : (pendingArticlesCount || 0),
          pendingReports: userReports.value.length
        }
      } catch (error) {
        console.error('获取统计数据失败:', error)
      }
    }

    const loadData = async () => {
      loading.value = true
      try {
        await Promise.all([
          fetchPendingPosts(),
          fetchReviewedPosts(),
          fetchUserReports(),
          fetchKnowledgeArticles()
        ])
        await fetchStats()
      } catch (error) {
        console.error('加载数据失败:', error)
      } finally {
        loading.value = false
      }
    }

    // 操作方法
    const approvePost = async (postId) => {
      if (!confirm('确定要通过此帖子吗？')) return

      try {
        // 更新帖子审核状态
        const { error: updateError } = await supabase
          .from('treehole_posts')
          .update({
            audit_status: 'approved',
            audit_time: new Date().toISOString(),
            auditor_id: 'current_admin' // 应该从auth store获取当前用户ID
          })
          .eq('id', postId)

        // 创建审核记录
        const { error: recordError } = await supabase
          .from('audit_records')
          .insert({
            target_id: postId,
            target_type: 'post',
            action: 'approve',
            new_status: 'approved',
            reason: '管理员审核通过',
            admin_id: 'current_admin'
          })

        // 更新本地状态
        const postIndex = pendingPosts.value.findIndex(post => post.id === postId)
        if (postIndex !== -1) {
          const post = pendingPosts.value[postIndex]
          post.audit_status = 'approved'
          post.audit_time = new Date().toISOString()
          pendingPosts.value.splice(postIndex, 1)
          reviewedPosts.value.unshift(post)
        }

        await fetchStats()
        alert('帖子已审核通过')
      } catch (error) {
        console.error('审核帖子失败:', error)
        alert('审核失败，请重试')
      }
    }

    const rejectPost = async (postId) => {
      if (!confirm('确定要拒绝此帖子吗？')) return

      const reason = prompt('请输入拒绝原因（可选）：')

      try {
        // 更新帖子审核状态
        const { error: updateError } = await supabase
          .from('treehole_posts')
          .update({
            audit_status: 'rejected',
            audit_time: new Date().toISOString(),
            auditor_id: 'current_admin', // 应该从auth store获取当前用户ID
            audit_reason: reason || '管理员审核拒绝'
          })
          .eq('id', postId)

        // 创建审核记录
        const { error: recordError } = await supabase
          .from('audit_records')
          .insert({
            target_id: postId,
            target_type: 'post',
            action: 'reject',
            new_status: 'rejected',
            reason: reason || '管理员审核拒绝',
            admin_id: 'current_admin'
          })

        // 更新本地状态
        const postIndex = pendingPosts.value.findIndex(post => post.id === postId)
        if (postIndex !== -1) {
          const post = pendingPosts.value[postIndex]
          post.audit_status = 'rejected'
          post.audit_time = new Date().toISOString()
          post.audit_reason = reason || '管理员审核拒绝'
          pendingPosts.value.splice(postIndex, 1)
          reviewedPosts.value.unshift(post)
        }

        await fetchStats()
        alert('帖子已拒绝')
      } catch (error) {
        console.error('拒绝帖子失败:', error)
        alert('操作失败，请重试')
      }
    }

    const approveKnowledge = async (articleId) => {
      if (!confirm('确定要通过此知识文章吗？')) return

      try {
        const { error } = await supabase
          .from('knowledge_articles')
          .update({
            is_published: true,
            updated_at: new Date().toISOString()
          })
          .eq('id', articleId)

        if (error) throw error

        // 更新本地数据
        const articleIndex = knowledgeArticles.value.findIndex(article => article.id === articleId)
        if (articleIndex !== -1) {
          knowledgeArticles.value[articleIndex].is_published = true
          knowledgeArticles.value[articleIndex].updated_at = new Date().toISOString()
        }

        await fetchStats()
        alert('知识文章已审核通过')
      } catch (error) {
        console.error('审核文章失败:', error)
        alert('审核失败，请重试')
      }
    }

    const handleReport = async (reportId, action) => {
      try {
        if (action === 'approved') {
          if (!confirm('确定要处理此举报吗？')) return
          
          // 更新举报状态
          const { error: reportError } = await supabase
            .from('reports')
            .update({
              status: 'resolved',
              resolved_at: new Date().toISOString(),
              resolved_by: 'current_admin', // 应该从auth store获取当前用户ID
              admin_notes: '管理员已处理'
            })
            .eq('id', reportId)
            
          alert('举报处理成功')
        } else {
          if (!confirm('确定要忽略此举报吗？')) return
          
          // 更新举报状态为忽略
          const { error: reportError } = await supabase
            .from('reports')
            .update({
              status: 'dismissed',
              resolved_at: new Date().toISOString(),
              resolved_by: 'current_admin',
              admin_notes: '管理员已忽略举报'
            })
            .eq('id', reportId)
            
          alert('举报已忽略')
        }
        
        // 重新加载举报列表
        await fetchUserReports()
        await fetchStats()
      } catch (error) {
        console.error('处理举报失败:', error)
        alert('操作失败，请重试')
      }
    }

    const viewPostDetail = (post) => {
      console.log('查看帖子详情:', post)
      // 可以打开详情弹窗或跳转到详情页
    }

    const viewKnowledge = (article) => {
      console.log('查看知识文章:', article)
      // 可以打开详情弹窗或跳转到详情页
    }

    const previewImage = (imageUrl) => {
      console.log('预览图片:', imageUrl)
      // 可以打开图片预览弹窗
    }

    const filterData = () => {
      // 筛选逻辑已在计算属性中实现
    }

    const formatTime = (dateString) => {
      if (!dateString) return ''
      const date = new Date(dateString)
      return date.toLocaleString('zh-CN')
    }

    // 监听标签页变化
    watch(activeTab, async (newTab) => {
      if (newTab === 'pending' && pendingPosts.value.length === 0) {
        await fetchPendingPosts()
      } else if (newTab === 'reviewed' && reviewedPosts.value.length === 0) {
        await fetchReviewedPosts()
      } else if (newTab === 'reports' && userReports.value.length === 0) {
        await fetchUserReports()
      } else if (newTab === 'knowledge' && knowledgeArticles.value.length === 0) {
        await fetchKnowledgeArticles()
      }
    })

    // 生命周期
    onMounted(() => {
      loadData()
    })

    return {
      // 响应式数据
      activeTab,
      loading,
      searchTerm,
      emotionFilter,
      categoryFilter,
      dateFilter,
      pendingPosts,
      reviewedPosts,
      userReports,
      knowledgeArticles,
      stats,

      // 计算属性
      filteredPendingPosts,
      filteredReviewedPosts,
      filteredKnowledgeArticles,

      // 方法
      debouncedSearch,
      approvePost,
      rejectPost,
      approveKnowledge,
      handleReport,
      viewPostDetail,
      viewKnowledge,
      previewImage,
      filterData,
      formatTime
    }
  }
}
</script>

<style scoped>
/* 自定义样式 */
.line-clamp-3 {
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.animate-spin {
  animation: spin 1s linear infinite;
}

@keyframes spin {
  from {
    transform: rotate(0deg);
  }
  to {
    transform: rotate(360deg);
  }
}
</style>