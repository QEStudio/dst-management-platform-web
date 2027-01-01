import http from "@/utils/axios"

// EasyTier Hub 服务器集成接口（后端 app/easytier，仅管理员可用）
export default {
  settings: {
    url: `/easytier/settings`,
    get: async function (data) {
      return await http.get(this.url, data)
    },
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  status: {
    url: `/easytier/status`,
    get: async function (data) {
      return await http.get(this.url, data)
    },
  },
  start: {
    url: `/easytier/start`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  stop: {
    url: `/easytier/stop`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  restart: {
    url: `/easytier/restart`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  devices: {
    url: `/easytier/devices`,
    get: async function (data) {
      return await http.get(this.url, data)
    },
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  devicesBatch: {
    url: `/easytier/devices/batch`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  deviceUpdate: {
    url: `/easytier/devices/update`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  deviceDelete: {
    url: `/easytier/devices/delete`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  deviceAdmin: {
    url: `/easytier/devices/admin`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  peers: {
    url: `/easytier/peers`,
    get: async function (data) {
      return await http.get(this.url, data)
    },
  },
  aclStats: {
    url: `/easytier/acl/stats`,
    get: async function (data) {
      return await http.get(this.url, data)
    },
  },
  aclApply: {
    url: `/easytier/acl/apply`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  groups: {
    url: `/easytier/groups`,
    get: async function (data) {
      return await http.get(this.url, data)
    },
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  groupUpdate: {
    url: `/easytier/groups/update`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  groupDelete: {
    url: `/easytier/groups/delete`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  clientConfig: {
    url: `/easytier/client_config`,
    get: async function (data) {
      return await http.get(this.url, data)
    },
  },

  // 生成/轮换设备订阅令牌（返回订阅路径，前端拼 origin 成完整链接）
  subscribe: {
    url: `/easytier/devices/subscribe`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
  // 生成/轮换网络组订阅令牌（组订阅：组内成员一行一条服务器）
  groupSubscribe: {
    url: `/easytier/groups/subscribe`,
    post: async function (data) {
      return await http.post(this.url, data)
    },
  },
}
