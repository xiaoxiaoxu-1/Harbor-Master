<template>
  <Layout>
    <!-- 页面头部 -->
    <div class="mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h2 class="text-2xl font-bold text-text-primary">操作日志</h2>
          <nav class="flex items-center space-x-2 text-sm text-text-secondary mt-1">
            <span>首页</span>
            <i class="fas fa-chevron-right text-xs"></i>
            <span>操作日志</span>
          </nav>
        </div>
        <div class="flex items-center space-x-3">
          <button class="px-4 py-2 bg-white border border-gray-300 rounded-lg text-sm font-medium text-text-secondary hover:bg-gray-50">
            <i class="fas fa-download mr-2"></i>导出日志
          </button>
        </div>
      </div>
    </div>

    <!-- 搜索和筛选 -->
    <div class="bg-white rounded-xl shadow-card p-6 mb-6">
      <div class="grid grid-cols-1 md:grid-cols-5 gap-4">
        <div class="md:col-span-2">
          <div class="relative">
            <input 
              type="text" 
              placeholder="搜索操作人员、操作内容..." 
              class="w-full pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent"
            >
            <i class="fas fa-search absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400"></i>
          </div>
        </div>
        <div>
          <select class="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm">
            <option value="">操作类型</option>
            <option value="login">登录</option>
            <option value="logout">退出</option>
            <option value="create">新增</option>
            <option value="update">修改</option>
            <option value="delete">删除</option>
          </select>
        </div>
        <div>
          <select class="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm">
            <option value="">操作结果</option>
            <option value="success">成功</option>
            <option value="fail">失败</option>
          </select>
        </div>
        <div>
          <input type="date" class="w-full border border-gray-300 rounded-lg px-3 py-2 text-sm">
        </div>
      </div>
    </div>

    <!-- 日志列表 -->
    <div class="bg-white rounded-xl shadow-card overflow-hidden">
      <div class="overflow-x-auto">
        <table class="w-full">
          <thead>
            <tr class="bg-gray-50 border-b border-gray-200">
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">时间</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">操作人员</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">操作类型</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">操作内容</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">IP地址</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">结果</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">操作</th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-for="log in logs" :key="log.id" class="hover:bg-gray-50">
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{{ log.time }}</td>
              <td class="px-6 py-4 whitespace-nowrap">
                <div class="flex items-center">
                  <img :src="log.avatar" :alt="log.user" class="w-8 h-8 rounded-full">
                  <div class="ml-3">
                    <div class="text-sm font-medium text-gray-900">{{ log.user }}</div>
                  </div>
                </div>
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span :class="getTypeClass(log.type)" class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full">
                  {{ log.typeText }}
                </span>
              </td>
              <td class="px-6 py-4 text-sm text-gray-500">{{ log.content }}</td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{{ log.ip }}</td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span :class="getResultClass(log.result)" class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full">
                  {{ log.resultText }}
                </span>
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                <button class="text-indigo-600 hover:text-indigo-900">详情</button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
      
      <!-- 分页 -->
      <div class="px-6 py-4 bg-gray-50 border-t border-gray-200">
        <div class="flex items-center justify-between">
          <div class="text-sm text-gray-700">
            显示 <span class="font-medium">1-10</span> 共 <span class="font-medium">1,247</span> 条记录
          </div>
          <div class="flex space-x-2">
            <button class="px-3 py-1 border border-gray-300 rounded text-sm">上一页</button>
            <button class="px-3 py-1 bg-primary text-white rounded text-sm">1</button>
            <button class="px-3 py-1 border border-gray-300 rounded text-sm">2</button>
            <button class="px-3 py-1 border border-gray-300 rounded text-sm">3</button>
            <button class="px-3 py-1 border border-gray-300 rounded text-sm">下一页</button>
          </div>
        </div>
      </div>
    </div>
  </Layout>
</template>

<script>
import Layout from '../components/Layout.vue'

export default {
  name: 'OperationLog',
  components: {
    Layout
  },
  setup() {
    // 模拟日志数据
    const logs = [
      {
        id: 1,
        time: '2024-01-20 14:30:25',
        user: '管理员',
        avatar: 'https://s.coze.cn/image/asCDH41bcpc/',
        type: 'login',
        typeText: '登录',
        content: '用户登录系统',
        ip: '192.168.1.100',
        result: 'success',
        resultText: '成功'
      },
      {
        id: 2,
        time: '2024-01-20 14:28:10',
        user: '张三',
        avatar: 'https://s.coze.cn/image/asCDH41bcpc/',
        type: 'delete',
        typeText: '删除',
        content: '删除用户帖子',
        ip: '192.168.1.101',
        result: 'success',
        resultText: '成功'
      },
      {
        id: 3,
        time: '2024-01-20 14:25:45',
        user: '李四',
        avatar: 'https://s.coze.cn/image/asCDH41bcpc/',
        type: 'update',
        typeText: '修改',
        content: '修改用户权限',
        ip: '192.168.1.102',
        result: 'fail',
        resultText: '失败'
      }
    ]

    const getTypeClass = (type) => {
      switch (type) {
        case 'login':
          return 'bg-blue-100 text-blue-800'
        case 'logout':
          return 'bg-gray-100 text-gray-800'
        case 'create':
          return 'bg-green-100 text-green-800'
        case 'update':
          return 'bg-yellow-100 text-yellow-800'
        case 'delete':
          return 'bg-red-100 text-red-800'
        default:
          return 'bg-gray-100 text-gray-800'
      }
    }

    const getResultClass = (result) => {
      return result === 'success' 
        ? 'bg-green-100 text-green-800' 
        : 'bg-red-100 text-red-800'
    }

    return {
      logs,
      getTypeClass,
      getResultClass
    }
  }
}
</script>

<style scoped>
/* 样式已通过全局CSS定义 */
</style>