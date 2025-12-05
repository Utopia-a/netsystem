import { ElMessage } from 'element-plus'
import router from '../router'
import axios from "axios";

// 优先使用环境变量，如果没有则使用相对路径 /api（通过 Nginx 反向代理）
// 确保 baseURL 始终是有效值，避免 Invalid URL 错误
let baseURL = import.meta.env.VITE_BASE_URL
// 处理 undefined、null、空字符串等情况
if (!baseURL || (typeof baseURL === 'string' && baseURL.trim() === '')) {
    baseURL = '/api'
}
// 如果是相对路径，确保以 / 开头
if (typeof baseURL === 'string' && !baseURL.startsWith('/') && !baseURL.startsWith('http')) {
    baseURL = '/' + baseURL
}

const request = axios.create({
    baseURL: baseURL,
    timeout: 30000  // 后台接口超时时间设置
})

// request 拦截器
// 可以自请求发送前对请求做一些处理
request.interceptors.request.use(config => {
    config.headers['Content-Type'] = 'application/json;charset=utf-8';
    return config
}, error => {
    return Promise.reject(error)
});

// response 拦截器
// 可以在接口响应后统一处理结果
request.interceptors.response.use(
    response => {
        let res = response.data;
        // 如果是返回的文件
        if (response.config.responseType === 'blob') {
            return res
        }
        // 兼容服务端返回的字符串数据
        if (typeof res === 'string') {
            res = res ? JSON.parse(res) : res
        }
        // 当权限验证不通过的时候给出提示
        if (res.code === '401') {
            ElMessage.error(res.msg);
            router.push("/login")
        }
        return res;
    },
        error => {
        console.log('err' + error)
        return Promise.reject(error)
    }
)


export default request
