import http.server
import socketserver

# 设置监听端口
PORT = 8000

# 自定义请求处理器
class MyRequestHandler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        # 发送 200 状态码
        self.send_response(200)
        # 设置响应头
        self.send_header('Content-type', 'text/html')
        self.end_headers()
        
        # 根据请求路径返回不同的内容（类似 Gin 的简单路由）
        if self.path == '/':
            response = "Hello, World! 这是首页。V2"
        elif self.path == '/health':
            response = "OK"
        else:
            self.send_response(404)
            response = "404 Page Not Found"
            
        # 写入响应体（需要编码为 bytes）
        self.wfile.write(response.encode('utf-8'))

# 启动服务器
if __name__ == "__main__":
    # 允许端口复用，方便在 Docker 中频繁重启测试
    socketserver.TCPServer.allow_reuse_address = True
    
    with socketserver.TCPServer(("", PORT), MyRequestHandler) as httpd:
        print(f"服务已启动，正在监听端口 {PORT}...")
        httpd.serve_forever()
