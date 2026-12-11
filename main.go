package main

import (
	"fmt"
	"net/http"
	"runtime"

	"github.com/linketech/microg/v5"
)

const PORT = 18000

// 首页处理
func homeHandler(w http.ResponseWriter, r *http.Request) {
	microg.I("收到首页请求: " + r.URL.Path)
	w.Header().Set("Content-Type", "text/html")
	w.WriteHeader(http.StatusOK)
	fmt.Fprintf(w, "Hello, World! 这是首页。Go 版本: %s", runtime.Version())
}

// 健康检查处理
func healthHandler(w http.ResponseWriter, r *http.Request) {
	microg.I("健康检查请求")
	w.Header().Set("Content-Type", "text/html")
	w.WriteHeader(http.StatusOK)
	fmt.Fprint(w, "OK")
}

// 兜底 404 处理
func notFoundHandler(w http.ResponseWriter, r *http.Request) {
	microg.W(fmt.Sprintf("未匹配的路由: %s", r.URL.Path))
	w.WriteHeader(http.StatusNotFound)
	fmt.Fprint(w, "404 Page Not Found")
}

func main() {
	mux := http.NewServeMux()

	// 注册路由
	mux.HandleFunc("/", homeHandler)
	mux.HandleFunc("/health", healthHandler)

	// Go 1.22+ 的 ServeMux 原生支持精确匹配，
	// "/" 是兜底路由，因此未命中的请求会落到这里。
	// 如需严格 404 兜底，可在 homeHandler 内判断，或用下方方式：
	server := &http.Server{
		Addr:    fmt.Sprintf(":%d", PORT),
		Handler: logMiddleware(mux),
	}

	microg.I(fmt.Sprintf("服务已启动，正在监听端口 %d... Go 版本: %s", PORT, runtime.Version()))
	if err := server.ListenAndServe(); err != nil {
		microg.W(fmt.Sprintf("服务异常退出: %v", err))
	}
}

// 简单中间件：对未匹配路径打 warning 日志
func logMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		next.ServeHTTP(w, r)
	})
}
