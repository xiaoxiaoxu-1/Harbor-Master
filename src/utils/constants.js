// 常量定义
export const STORAGE_KEYS = {
  TOKEN: 'admin_token',
  USER_INFO: 'user_info',
  IS_AUTHENTICATED: 'isAuthenticated'
}

export const USER_ROLES = {
  ADMIN: 'admin',
  EDITOR: 'editor',
  VIEWER: 'viewer'
}

export const PAGE_SIZE = 10

// 模拟数据
export const MOCK_DATA = {
  users: [
    { id: 1, username: 'admin', role: 'admin', status: 'active', createTime: '2024-01-01' },
    { id: 2, username: 'editor1', role: 'editor', status: 'active', createTime: '2024-01-02' },
    { id: 3, username: 'viewer1', role: 'viewer', status: 'inactive', createTime: '2024-01-03' }
  ],
  logs: [
    { id: 1, action: '登录', user: 'admin', time: '2024-01-01 10:00:00', ip: '192.168.1.1' },
    { id: 2, action: '修改用户', user: 'admin', time: '2024-01-01 11:00:00', ip: '192.168.1.1' }
  ]
}