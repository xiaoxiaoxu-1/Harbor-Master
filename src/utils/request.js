// HTTP请求工具函数
import { ElMessage } from 'element-plus'

export const request = (url, options = {}) => {
  const defaultOptions = {
    headers: {
      'Content-Type': 'application/json',
    },
    credentials: 'include'
  }

  return fetch(url, { ...defaultOptions, ...options })
    .then(async response => {
      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`)
      }
      return response.json()
    })
    .catch(error => {
      ElMessage.error(`请求失败: ${error.message}`)
      throw error
    })
}

// 模拟API请求
export const mockRequest = (data, delay = 1000) => {
  return new Promise((resolve) => {
    setTimeout(() => {
      resolve({
        code: 200,
        data,
        message: 'success'
      })
    }, delay)
  })
}