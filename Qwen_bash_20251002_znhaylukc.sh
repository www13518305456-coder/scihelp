#!/bin/bash

# ==============================
# 提笔科研 - 论文预审系统 一键部署脚本
# 适用系统：Ubuntu 22.04 / 24.04
# 运行方式：chmod +x deploy.sh && sudo ./deploy.sh
# ==============================

set -e  # 遇错退出

echo "🚀 开始部署「提笔科研 - 论文预审系统」..."

# 1. 更新系统
apt update -y
apt upgrade -y

# 2. 安装必要软件
apt install -y python3 python3-pip nginx git curl ufw

# 3. 创建项目目录
PROJECT_DIR="/var/www/tibi-pre-review"
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

# 4. 创建前端 index.html（从你提供的内容生成）
cat > index.html << 'EOF'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>提笔科研 - 论文预审系统</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
  <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.8/dist/chart.umd.min.js"></script>
  <!-- 配置Tailwind -->
  <script>
    tailwind.config = {
      theme: {
        extend: {
          colors: {
            primary: '#165DFF',
            secondary: '#36CFC9',
            accent: '#722ED1',
            neutral: '#F2F3F5',
            'neutral-dark': '#4E5969',
            success: '#52C41A',
            warning: '#FAAD14',
            danger: '#FF4D4F',
          },
          fontFamily: {
            inter: ['Inter', 'system-ui', 'sans-serif'],
          },
          boxShadow: {
            'card': '0 10px 30px -5px rgba(0, 0, 0, 0.1)',
            'hover': '0 20px 40px -5px rgba(22, 93, 255, 0.15)',
          }
        },
      }
    }
  </script>
  <style type="text/tailwindcss">
    @layer utilities {
      .content-auto {
        content-visibility: auto;
      }
      .text-shadow {
        text-shadow: 0 2px 4px rgba(0,0,0,0.1);
      }
      .transition-all-300 {
        transition: all 300ms ease-in-out;
      }
      .gradient-bg {
        background: linear-gradient(135deg, #165DFF 0%, #722ED1 100%);
      }
      .step-active {
        border-color: #165DFF;
        background-color: #165DFF;
        color: white;
      }
      .step-completed {
        border-color: #165DFF;
        background-color: white;
        color: #165DFF;
      }
      .step-pending {
        border-color: #D9D9D9;
        background-color: white;
        color: #8C8C8C;
      }
    }
  </style>
</head>
<body class="font-inter bg-gray-50 text-gray-800 min-h-screen flex flex-col">
  <!-- 顶部导航 -->
  <header class="bg-white shadow-sm sticky top-0 z-50 transition-all duration-300">
    <div class="container mx-auto px-4 py-3 flex justify-between items-center">
      <div class="flex items-center space-x-2">
        <div class="w-10 h-10 rounded-lg gradient-bg flex items-center justify-center">
          <i class="fa fa-pencil text-white text-xl"></i>
        </div>
        <h1 class="text-xl font-bold text-gray-800">提笔科研</h1>
      </div>
      <div class="hidden md:flex items-center space-x-6">
        <a href="#" class="text-gray-600 hover:text-primary transition-colors">首页</a>
        <a href="#" class="text-gray-600 hover:text-primary transition-colors">服务介绍</a>
        <a href="#" class="text-gray-600 hover:text-primary transition-colors">期刊导航</a>
        <a href="#" class="text-gray-600 hover:text-primary transition-colors">成功案例</a>
        <a href="#" class="text-gray-600 hover:text-primary transition-colors">关于我们</a>
      </div>
      <div class="flex items-center space-x-4">
        <button class="hidden md:block px-4 py-2 rounded-full bg-primary/10 text-primary hover:bg-primary/20 transition-colors">
          登录
        </button>
        <button class="px-4 py-2 rounded-full bg-primary text-white hover:bg-primary/90 transition-colors shadow-md hover:shadow-lg">
          注册
        </button>
        <button class="md:hidden text-gray-600">
          <i class="fa fa-bars text-xl"></i>
        </button>
      </div>
    </div>
  </header>
  <!-- 主横幅 -->
  <section class="gradient-bg text-white py-12 md:py-20">
    <div class="container mx-auto px-4">
      <div class="max-w-3xl mx-auto text-center">
        <h2 class="text-[clamp(1.8rem,5vw,3rem)] font-bold mb-4 text-shadow">论文预审系统</h2>
        <p class="text-white/90 text-lg md:text-xl mb-8">专业的学术论文预审服务，助力您的研究成果快速发表</p>
        <div class="flex flex-wrap justify-center gap-4">
          <div class="flex items-center bg-white/10 px-4 py-2 rounded-full">
            <i class="fa fa-check-circle mr-2"></i>
            <span>3-5个工作日出结果</span>
          </div>
          <div class="flex items-center bg-white/10 px-4 py-2 rounded-full">
            <i class="fa fa-check-circle mr-2"></i>
            <span>高录用率保障</span>
          </div>
          <div class="flex items-center bg-white/10 px-4 py-2 rounded-full">
            <i class="fa fa-check-circle mr-2"></i>
            <span>全程学术合规</span>
          </div>
        </div>
      </div>
    </div>
  </section>
  <!-- 统计数据 -->
  <section class="py-10 bg-white">
    <div class="container mx-auto px-4">
      <div class="grid grid-cols-2 md:grid-cols-4 gap-6 text-center">
        <div class="p-6 rounded-xl bg-neutral hover:shadow-card transition-all-300">
          <div class="text-3xl md:text-4xl font-bold text-primary mb-2" id="counter1">5000+</div>
          <div class="text-neutral-dark">成功发表论文</div>
        </div>
        <div class="p-6 rounded-xl bg-neutral hover:shadow-card transition-all-300">
          <div class="text-3xl md:text-4xl font-bold text-primary mb-2" id="counter2">300+</div>
          <div class="text-neutral-dark">合作期刊</div>
        </div>
        <div class="p-6 rounded-xl bg-neutral hover:shadow-card transition-all-300">
          <div class="text-3xl md:text-4xl font-bold text-primary mb-2" id="counter3">98%</div>
          <div class="text-neutral-dark">客户满意度</div>
        </div>
        <div class="p-6 rounded-xl bg-neutral hover:shadow-card transition-all-300">
          <div class="text-3xl md:text-4xl font-bold text-primary mb-2" id="counter4">10+</div>
          <div class="text-neutral-dark">专业领域覆盖</div>
        </div>
      </div>
    </div>
  </section>
  <!-- 主内容区 -->
  <main class="flex-grow py-10">
    <div class="container mx-auto px-4">
      <div class="max-w-4xl mx-auto bg-white rounded-2xl shadow-card overflow-hidden">
        <!-- 进度指示器 -->
        <div class="border-b">
          <div class="px-6 py-6">
            <div class="flex items-center justify-between">
              <div class="flex flex-col items-center w-1/5">
                <div class="w-10 h-10 rounded-full border-2 step-active flex items-center justify-center mb-2">
                  <i class="fa fa-file-text-o"></i>
                </div>
                <span class="text-sm font-medium text-primary">阅读须知</span>
              </div>
              <div class="w-1/5 h-0.5 bg-gray-200 relative">
                <div class="absolute inset-0 bg-primary" id="progress-1" style="width: 0%"></div>
              </div>
              <div class="flex flex-col items-center w-1/5">
                <div class="w-10 h-10 rounded-full border-2 step-pending flex items-center justify-center mb-2">
                  <i class="fa fa-info-circle"></i>
                </div>
                <span class="text-sm font-medium text-gray-500">论文信息</span>
              </div>
              <div class="w-1/5 h-0.5 bg-gray-200 relative">
                <div class="absolute inset-0 bg-primary" id="progress-2" style="width: 0%"></div>
              </div>
              <div class="flex flex-col items-center w-1/5">
                <div class="w-10 h-10 rounded-full border-2 step-pending flex items-center justify-center mb-2">
                  <i class="fa fa-check"></i>
                </div>
                <span class="text-sm font-medium text-gray-500">提交完成</span>
              </div>
            </div>
          </div>
        </div>
        <!-- 表单步骤容器 -->
        <div class="p-6 md:p-8">
          <!-- 步骤1：预审须知 -->
          <div id="step-1" class="step-content">
            <div class="flex justify-between items-center mb-6">
              <h3 class="text-2xl font-bold text-gray-800">预审须知</h3>
              <button id="collapse-info" class="text-primary flex items-center">
                <span>点击收起</span>
                <i class="fa fa-chevron-up ml-1"></i>
              </button>
            </div>
            <div id="instructions" class="bg-neutral rounded-xl p-6 mb-8">
              <ul class="space-y-6">
                <li class="flex">
                  <div class="flex-shrink-0 w-6 h-6 rounded-full bg-primary text-white flex items-center justify-center mr-4 mt-0.5">1</div>
                  <div>
                    <p>文章提交预审后，请您务必添加专属科研助理，将在3~5个工作日内告知您预审结果。为了评估的准确性，请您提交完整文章。</p>
                  </div>
                </li>
                <li class="flex">
                  <div class="flex-shrink-0 w-6 h-6 rounded-full bg-primary text-white flex items-center justify-center mr-4 mt-0.5">2</div>
                  <div>
                    <p>在填写个人信息时，请您务必将微信昵称填写正确，因为科研助理是通过微信与您联系的，如果填写的微信昵称与您实际不符，在告知预审结果时，科研助理将无法找到对应的文章作者。</p>
                  </div>
                </li>
                <li class="flex">
                  <div class="flex-shrink-0 w-6 h-6 rounded-full bg-primary text-white flex items-center justify-center mr-4 mt-0.5">3</div>
                  <div>
                    <p>若预审通过，提笔官方公众号和科研顾问会向您进一步反馈可录用方案的名称、分值、中科院分区和录用时间。如果双方对预审结果达成一致，则需要与我方签订咨询服务协议，以协助您结合审稿人的审稿意见进一步优化稿质量，以实现高录用结果。</p>
                  </div>
                </li>
                <li class="flex">
                  <div class="flex-shrink-0 w-6 h-6 rounded-full bg-primary text-white flex items-center justify-center mr-4 mt-0.5">4</div>
                  <div>
                    <p>签订咨询服务协议并协助您合规完善稿件质量后，稿件将通过作者邮箱投稿至期刊官网，作者全程监测邮件往来过程直至收到官方录用通知，符合学术规范，完全没有学术不端风险。</p>
                  </div>
                </li>
                <li class="flex">
                  <div class="flex-shrink-0 w-6 h-6 rounded-full bg-primary text-white flex items-center justify-center mr-4 mt-0.5">5</div>
                  <div>
                    <p>若预审未通过，则说明该稿件质量尚不达录用标准，提笔也无法进一步与您达成合作，那么该篇之于提笔而言无实际意义，我们会做系统删除处理，您不必有任何信息泄露的担忧；</p>
                  </div>
                </li>
              </ul>
            </div>
            <div class="flex items-center mb-8">
              <input type="checkbox" id="agree-terms" class="w-5 h-5 text-primary rounded border-gray-300 focus:ring-primary">
              <label for="agree-terms" class="ml-2 text-gray-700">我已阅读并同意以上预审须知</label>
            </div>
            <div class="flex justify-end">
              <button id="to-step-2" class="px-8 py-3 bg-primary text-white rounded-lg shadow-md hover:bg-primary/90 transition-all-300 disabled:opacity-50 disabled:cursor-not-allowed" disabled>
                下一步 <i class="fa fa-arrow-right ml-2"></i>
              </button>
            </div>
          </div>
          <!-- 步骤2：论文信息 -->
          <div id="step-2" class="step-content hidden">
            <div class="flex justify-between items-center mb-6">
              <h3 class="text-2xl font-bold text-gray-800">论文信息</h3>
              <button id="back-to-step-1" class="text-primary flex items-center">
                <i class="fa fa-arrow-left mr-1"></i>
                <span>返回</span>
              </button>
            </div>
            <form id="paper-form" class="space-y-6">
              <!-- 期刊类型 -->
              <div>
                <label for="journal-type" class="block text-sm font-medium text-gray-700 mb-1">期刊类型(可多选) <span class="text-danger">*</span></label>
                <select id="journal-type" name="journalType" multiple class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300 bg-white">
                  <option value="">请选择</option>
                  <option value="sci">SCI期刊</option>
                  <option value="ssci">SSCI期刊</option>
                  <option value="ei">EI期刊</option>
                  <option value="cssci">CSSCI期刊</option>
                  <option value="core">核心期刊</option>
                  <option value="general">普通期刊</option>
                </select>
                <p class="mt-1 text-xs text-gray-500">按住Ctrl键可多选</p>
              </div>
              <!-- 论文标题 -->
              <div>
                <label for="paper-title" class="block text-sm font-medium text-gray-700 mb-1">标题 <span class="text-danger">*</span></label>
                <input type="text" id="paper-title" name="paperTitle" placeholder="输入您的论文标题" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
              </div>
              <!-- 研究领域 -->
              <div>
                <label for="research-field" class="block text-sm font-medium text-gray-700 mb-1">研究领域 <span class="text-danger">*</span></label>
                <select id="research-field" name="researchField" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                  <option value="">请选择</option>
                  <option value="computer">计算机科学</option>
                  <option value="biology">生物学</option>
                  <option value="medicine">医学</option>
                  <option value="chemistry">化学</option>
                  <option value="physics">物理学</option>
                  <option value="engineering">工程学</option>
                  <option value="social">社会科学</option>
                  <option value="other">其他</option>
                </select>
              </div>
              <!-- 研究方向 -->
              <div>
                <label for="research-direction" class="block text-sm font-medium text-gray-700 mb-1">研究方向 <span class="text-danger">*</span></label>
                <input type="text" id="research-direction" name="researchDirection" placeholder="输入研究领域下的具体研究方向" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
              </div>
              <!-- 文章类型 -->
              <div>
                <label for="paper-type" class="block text-sm font-medium text-gray-700 mb-1">文章类型 <span class="text-danger">*</span></label>
                <select id="paper-type" name="paperType" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                  <option value="">请选择</option>
                  <option value="article">研究论文</option>
                  <option value="review">综述</option>
                  <option value="letter">通讯</option>
                  <option value="case">案例报告</option>
                  <option value="short">短篇报道</option>
                  <option value="other">其他</option>
                </select>
              </div>
              <!-- 投稿次数 -->
              <div>
                <label for="submission-count" class="block text-sm font-medium text-gray-700 mb-1">投稿次数 <span class="text-danger">*</span></label>
                <select id="submission-count" name="submissionCount" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                  <option value="">请选择</option>
                  <option value="0">未投稿</option>
                  <option value="1">1次</option>
                  <option value="2">2次</option>
                  <option value="3+">3次及以上</option>
                </select>
              </div>
              <div class="pt-4 flex justify-between">
                <button type="button" id="back-to-step-1-alt" class="px-6 py-3 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-all-300">
                  <i class="fa fa-arrow-left mr-2"></i> 上一步
                </button>
                <button type="button" id="to-step-3" class="px-8 py-3 bg-primary text-white rounded-lg shadow-md hover:bg-primary/90 transition-all-300 disabled:opacity-50 disabled:cursor-not-allowed" disabled>
                  下一步 <i class="fa fa-arrow-right ml-2"></i>
                </button>
              </div>
            </form>
          </div>
          <!-- 步骤3：上传论文和作者信息 -->
          <div id="step-3" class="step-content hidden">
            <div class="flex justify-between items-center mb-6">
              <h3 class="text-2xl font-bold text-gray-800">上传论文及作者信息</h3>
              <button id="back-to-step-2" class="text-primary flex items-center">
                <i class="fa fa-arrow-left mr-1"></i>
                <span>返回</span>
              </button>
            </div>
            <form id="author-form" class="space-y-8">
              <!-- 上传论文 -->
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-3">上传论文 <span class="text-danger">*</span></label>
                <div id="file-upload-area" class="border-2 border-dashed border-gray-300 rounded-lg p-8 text-center hover:border-primary transition-all-300 cursor-pointer bg-gray-50">
                  <div class="flex flex-col items-center">
                    <i class="fa fa-cloud-upload text-4xl text-gray-400 mb-3"></i>
                    <h4 class="text-lg font-medium text-gray-700 mb-1">点击从本地上传论文</h4>
                    <p class="text-sm text-gray-500 mb-3">支持PDF、Word格式，文件大小不超过20MB</p>
                    <input type="file" id="paper-file" name="paperFile" accept=".pdf,.doc,.docx" class="hidden">
                    <button type="button" class="px-4 py-2 bg-primary/10 text-primary rounded-lg hover:bg-primary/20 transition-all-300">
                      选择文件
                    </button>
                  </div>
                </div>
                <div id="file-preview" class="mt-4 hidden">
                  <div class="flex items-center p-3 bg-neutral rounded-lg">
                    <i class="fa fa-file-pdf-o text-danger text-xl mr-3"></i>
                    <div class="flex-grow">
                      <p id="file-name" class="font-medium"></p>
                      <p id="file-size" class="text-sm text-gray-500"></p>
                    </div>
                    <button type="button" id="remove-file" class="text-gray-400 hover:text-danger">
                      <i class="fa fa-times"></i>
                    </button>
                  </div>
                </div>
                <div class="mt-3 p-3 bg-warning/10 border border-warning/30 rounded-lg">
                  <p class="text-sm text-warning font-medium">提交要求：务必包含以下几个部分否则系统将判定无效</p>
                  <p class="text-sm text-warning mt-1">1.文章主体，2.数据图表，3.参考文献</p>
                </div>
                <a href="#" class="text-primary text-sm mt-2 inline-block">点击查看手机端上传教程</a>
              </div>
              <hr>
              <!-- 作者信息 -->
              <div>
                <h4 class="text-lg font-semibold text-gray-800 mb-4">作者信息</h4>
                <div class="space-y-6">
                  <!-- 姓名 -->
                  <div>
                    <label for="author-name" class="block text-sm font-medium text-gray-700 mb-1">姓名 <span class="text-danger">*</span></label>
                    <input type="text" id="author-name" name="authorName" placeholder="输入您的姓名" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                  </div>
                  <!-- 微信昵称 -->
                  <div>
                    <label for="wechat-name" class="block text-sm font-medium text-gray-700 mb-1">微信昵称 <span class="text-danger">*</span></label>
                    <input type="text" id="wechat-name" name="wechatName" placeholder="输入您的微信昵称" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                    <p class="mt-1 text-xs text-gray-500">请填写正确的微信昵称，以便科研助理联系您</p>
                  </div>
                  <!-- 学历 -->
                  <div>
                    <label for="education" class="block text-sm font-medium text-gray-700 mb-1">学历 <span class="text-danger">*</span></label>
                    <select id="education" name="education" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                      <option value="">请选择</option>
                      <option value="bachelor">本科</option>
                      <option value="master">硕士</option>
                      <option value="phd">博士</option>
                      <option value="postdoc">博士后</option>
                      <option value="other">其他</option>
                    </select>
                  </div>
                  <!-- 手机号 -->
                  <div>
                    <label for="phone" class="block text-sm font-medium text-gray-700 mb-1">手机号 <span class="text-danger">*</span></label>
                    <input type="tel" id="phone" name="phone" placeholder="输入您的手机号" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                  </div>
                  <!-- 验证码 -->
                  <div>
                    <label for="verify-code" class="block text-sm font-medium text-gray-700 mb-1">手机验证码 <span class="text-danger">*</span></label>
                    <div class="flex space-x-3">
                      <input type="text" id="verify-code" name="verifyCode" placeholder="输入您的手机验证码" class="flex-grow px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                      <button type="button" id="get-code" class="px-6 py-3 bg-gray-100 text-gray-700 rounded-lg hover:bg-gray-200 transition-all-300 whitespace-nowrap">
                        获取验证码
                      </button>
                    </div>
                  </div>
                  <!-- 身份 -->
                  <div>
                    <label for="identity" class="block text-sm font-medium text-gray-700 mb-1">身份 <span class="text-danger">*</span></label>
                    <select id="identity" name="identity" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                      <option value="">请选择</option>
                      <option value="student">学生</option>
                      <option value="teacher">教师</option>
                      <option value="researcher">科研人员</option>
                      <option value="doctor">医生</option>
                      <option value="other">其他</option>
                    </select>
                  </div>
                  <!-- 职称 -->
                  <div>
                    <label for="title" class="block text-sm font-medium text-gray-700 mb-1">职称 <span class="text-danger">*</span></label>
                    <select id="title" name="title" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                      <option value="">请选择</option>
                      <option value="none">无</option>
                      <option value="assistant">助理工程师/助教</option>
                      <option value="lecturer">讲师/工程师</option>
                      <option value="associate">副教授/高级工程师</option>
                      <option value="professor">教授/研究员</option>
                      <option value="other">其他</option>
                    </select>
                  </div>
                  <!-- 发文目的 -->
                  <div>
                    <label for="purpose" class="block text-sm font-medium text-gray-700 mb-1">发文目的 <span class="text-danger">*</span></label>
                    <select id="purpose" name="purpose" class="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all-300">
                      <option value="">请选择</option>
                      <option value="graduation">毕业要求</option>
                      <option value="title">职称评定</option>
                      <option value="project">项目结题</option>
                      <option value="academic">学术交流</option>
                      <option value="other">其他</option>
                    </select>
                  </div>
                  <!-- 隐私声明 -->
                  <div class="flex items-start mt-6">
                    <input type="checkbox" id="agree-privacy" class="w-5 h-5 text-primary rounded border-gray-300 focus:ring-primary mt-1">
                    <label for="agree-privacy" class="ml-2 text-gray-700">
                      请仔细阅读并同意<a href="#" class="text-primary">《隐私声明》</a>
                    </label>
                  </div>
                </div>
              </div>
              <div class="pt-4 flex justify-between">
                <button type="button" id="back-to-step-2-alt" class="px-6 py-3 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-all-300">
                  <i class="fa fa-arrow-left mr-2"></i> 上一步
                </button>
                <button type="button" id="submit-paper" class="px-8 py-3 bg-primary text-white rounded-lg shadow-md hover:bg-primary/90 transition-all-300 disabled:opacity-50 disabled:cursor-not-allowed" disabled>
                  确认提交预审 <i class="fa fa-check ml-2"></i>
                </button>
              </div>
            </form>
          </div>
          <!-- 步骤4：提交成功 -->
          <div id="step-4" class="step-content hidden text-center py-8">
            <div class="w-20 h-20 bg-success/10 rounded-full flex items-center justify-center mx-auto mb-6">
              <i class="fa fa-check text-4xl text-success"></i>
            </div>
            <h3 class="text-2xl font-bold text-gray-800 mb-3">提交成功！</h3>
            <p class="text-gray-600 mb-6 max-w-md mx-auto">您的论文已成功提交预审，我们将在3-5个工作日内通过微信联系您，请保持通讯畅通。</p>
            <div class="bg-neutral rounded-xl p-6 max-w-md mx-auto mb-8 text-left">
              <h4 class="font-medium text-gray-800 mb-4">预审编号</h4>
              <p class="text-2xl font-mono font-bold text-primary" id="pre-review-code">PR-20230615-8724</p>
              <p class="text-sm text-gray-500 mt-2">请妥善保存此编号，以便查询预审进度</p>
            </div>
            <div class="flex flex-col sm:flex-row justify-center gap-4">
              <button id="check-status" class="px-6 py-3 bg-primary text-white rounded-lg shadow-md hover:bg-primary/90 transition-all-300">
                <i class="fa fa-search mr-2"></i> 查询预审进度
              </button>
              <button id="submit-another" class="px-6 py-3 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-all-300">
                <i class="fa fa-plus mr-2"></i> 提交另一篇论文
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  </main>
  <!-- 服务优势 -->
  <section class="py-16 bg-neutral">
    <div class="container mx-auto px-4">
      <div class="text-center mb-12">
        <h2 class="text-3xl md:text-4xl font-bold text-gray-800 mb-4">我们的服务优势</h2>
        <p class="text-gray-600 max-w-2xl mx-auto">提笔科研致力于为科研工作者提供专业、高效的论文预审服务，助力您的学术成果快速发表</p>
      </div>
      <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
        <div class="bg-white rounded-xl p-6 shadow-card hover:shadow-hover transition-all-300">
          <div class="w-14 h-14 rounded-lg bg-primary/10 flex items-center justify-center mb-5">
            <i class="fa fa-clock-o text-2xl text-primary"></i>
          </div>
          <h3 class="text-xl font-bold text-gray-800 mb-3">快速响应</h3>
          <p class="text-gray-600">3-5个工作日内完成预审评估，及时反馈结果，不耽误您的投稿计划</p>
        </div>
        <div class="bg-white rounded-xl p-6 shadow-card hover:shadow-hover transition-all-300">
          <div class="w-14 h-14 rounded-lg bg-primary/10 flex items-center justify-center mb-5">
            <i class="fa fa-check-circle text-2xl text-primary"></i>
          </div>
          <h3 class="text-xl font-bold text-gray-800 mb-3">专业评估</h3>
          <p class="text-gray-600">由资深编辑和领域专家组成的团队，提供专业、客观的预审意见</p>
        </div>
        <div class="bg-white rounded-xl p-6 shadow-card hover:shadow-hover transition-all-300">
          <div class="w-14 h-14 rounded-lg bg-primary/10 flex items-center justify-center mb-5">
            <i class="fa fa-shield text-2xl text-primary"></i>
          </div>
          <h3 class="text-xl font-bold text-gray-800 mb-3">信息安全</h3>
          <p class="text-gray-600">严格的隐私保护措施，未通过预审的论文将自动删除，保障您的科研成果安全</p>
        </div>
      </div>
    </div>
  </section>
  <!-- 页脚 -->
  <footer class="bg-gray-900 text-white pt-16 pb-8">
    <div class="container mx-auto px-4">
      <div class="grid grid-cols-1 md:grid-cols-4 gap-8 mb-12">
        <div>
          <div class="flex items-center space-x-2 mb-6">
            <div class="w-10 h-10 rounded-lg gradient-bg flex items-center justify-center">
              <i class="fa fa-pencil text-white text-xl"></i>
            </div>
            <h3 class="text-xl font-bold">提笔科研</h3>
          </div>
          <p class="text-gray-400 mb-6">专业的学术论文预审服务平台，助力科研工作者快速发表成果</p>
          <div class="flex space-x-4">
            <a href="#" class="w-10 h-10 rounded-full bg-gray-800 flex items-center justify-center hover:bg-primary transition-colors">
              <i class="fa fa-weixin"></i>
            </a>
            <a href="#" class="w-10 h-10 rounded-full bg-gray-800 flex items-center justify-center hover:bg-primary transition-colors">
              <i class="fa fa-weibo"></i>
            </a>
            <a href="#" class="w-10 h-10 rounded-full bg-gray-800 flex items-center justify-center hover:bg-primary transition-colors">
              <i class="fa fa-envelope"></i>
            </a>
          </div>
        </div>
        <div>
          <h4 class="text-lg font-semibold mb-6">服务项目</h4>
          <ul class="space-y-3">
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">SCI论文预审</a></li>
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">SSCI论文预审</a></li>
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">EI论文预审</a></li>
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">核心期刊预审</a></li>
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">论文修改指导</a></li>
          </ul>
        </div>
        <div>
          <h4 class="text-lg font-semibold mb-6">关于我们</h4>
          <ul class="space-y-3">
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">公司简介</a></li>
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">专家团队</a></li>
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">成功案例</a></li>
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">合作伙伴</a></li>
            <li><a href="#" class="text-gray-400 hover:text-white transition-colors">联系我们</a></li>
          </ul>
        </div>
        <div>
          <h4 class="text-lg font-semibold mb-6">联系方式</h4>
          <ul class="space-y-3">
            <li class="flex items-start">
              <i class="fa fa-phone text-gray-400 mt-1 mr-3"></i>
              <span class="text-gray-400">400-123-4567</span>
            </li>
            <li class="flex items-start">
              <i class="fa fa-envelope text-gray-400 mt-1 mr-3"></i>
              <span class="text-gray-400">service@tibisci.com</span>
            </li>
            <li class="flex items-start">
              <i class="fa fa-map-marker text-gray-400 mt-1 mr-3"></i>
              <span class="text-gray-400">北京市海淀区中关村大街1号</span>
            </li>
          </ul>
        </div>
      </div>
      <div class="border-t border-gray-800 pt-8">
        <div class="flex flex-col md:flex-row justify-between items-center">
          <p class="text-gray-500 text-sm mb-4 md:mb-0">© 2023 提笔科研. 保留所有权利</p>
          <div class="flex space-x-6">
            <a href="#" class="text-gray-500 hover:text-gray-300 text-sm">隐私政策</a>
            <a href="#" class="text-gray-500 hover:text-gray-300 text-sm">服务条款</a>
            <a href="#" class="text-gray-500 hover:text-gray-300 text-sm">网站地图</a>
          </div>
        </div>
      </div>
    </div>
  </footer>
  <!-- 回到顶部按钮 -->
  <button id="back-to-top" class="fixed bottom-8 right-8 w-12 h-12 rounded-full bg-primary text-white shadow-lg flex items-center justify-center opacity-0 invisible transition-all-300 hover:bg-primary/90">
    <i class="fa fa-chevron-up"></i>
  </button>
  <!-- JavaScript -->
  <script>
    // DOM元素
    const step1 = document.getElementById('step-1');
    const step2 = document.getElementById('step-2');
    const step3 = document.getElementById('step-3');
    const step4 = document.getElementById('step-4');
    const toStep2Btn = document.getElementById('to-step-2');
    const toStep3Btn = document.getElementById('to-step-3');
    const submitBtn = document.getElementById('submit-paper');
    const backToStep1Btn = document.getElementById('back-to-step-1');
    const backToStep1AltBtn = document.getElementById('back-to-step-1-alt');
    const backToStep2Btn = document.getElementById('back-to-step-2');
    const backToStep2AltBtn = document.getElementById('back-to-step-2-alt');
    const agreeTermsCheckbox = document.getElementById('agree-terms');
    const collapseInfoBtn = document.getElementById('collapse-info');
    const instructions = document.getElementById('instructions');
    const fileUploadArea = document.getElementById('file-upload-area');
    const paperFileInput = document.getElementById('paper-file');
    const filePreview = document.getElementById('file-preview');
    const fileName = document.getElementById('file-name');
    const fileSize = document.getElementById('file-size');
    const removeFileBtn = document.getElementById('remove-file');
    const agreePrivacyCheckbox = document.getElementById('agree-privacy');
    const checkStatusBtn = document.getElementById('check-status');
    const submitAnotherBtn = document.getElementById('submit-another');
    const backToTopBtn = document.getElementById('back-to-top');
    const getCodeBtn = document.getElementById('get-code');
    // 进度条元素
    const progress1 = document.getElementById('progress-1');
    const progress2 = document.getElementById('progress-2');
    // 步骤元素
    const stepElements = document.querySelectorAll('.step-content');
    const stepIndicators = document.querySelectorAll('.rounded-full.border-2');
    // 表单字段验证
    const formFields = [
      'journal-type', 'paper-title', 'research-field', 
      'research-direction', 'paper-type', 'submission-count'
    ];
    const authorFields = [
      'author-name', 'wechat-name', 'education', 'phone', 
      'verify-code', 'identity', 'title', 'purpose'
    ];
    // 折叠/展开须知
    let isCollapsed = false;
    collapseInfoBtn.addEventListener('click', () => {
      isCollapsed = !isCollapsed;
      if (isCollapsed) {
        instructions.style.maxHeight = '100px';
        instructions.style.overflow = 'hidden';
        collapseInfoBtn.innerHTML = '<span>点击展开</span><i class="fa fa-chevron-down ml-1"></i>';
      } else {
        instructions.style.maxHeight = '1000px';
        instructions.style.overflow = 'visible';
        collapseInfoBtn.innerHTML = '<span>点击收起</span><i class="fa fa-chevron-up ml-1"></i>';
      }
    });
    // 同意条款 checkbox 事件
    agreeTermsCheckbox.addEventListener('change', () => {
      toStep2Btn.disabled = !agreeTermsCheckbox.checked;
    });
    // 表单字段验证
    function validateFormFields(fields) {
      return fields.every(fieldId => {
        const field = document.getElementById(fieldId);
        if (field.type === 'select-multiple') {
          return field.selectedOptions.length > 0;
        }
        return field.value.trim() !== '';
      });
    }
    // 监听表单字段变化
    formFields.forEach(fieldId => {
      const field = document.getElementById(fieldId);
      field.addEventListener('change', () => {
        toStep3Btn.disabled = !validateFormFields(formFields);
      });
      field.addEventListener('input', () => {
        toStep3Btn.disabled = !validateFormFields(formFields);
      });
    });
    // 监听作者信息字段变化
    authorFields.forEach(fieldId => {
      const field = document.getElementById(fieldId);
      field.addEventListener('change', checkAuthorFormValidity);
      field.addEventListener('input', checkAuthorFormValidity);
    });
    // 检查作者表单是否有效
    function checkAuthorFormValidity() {
      const allFieldsValid = validateFormFields(authorFields);
      const fileSelected = paperFileInput.files.length > 0;
      const privacyAgreed = agreePrivacyCheckbox.checked;
      submitBtn.disabled = !(allFieldsValid && fileSelected && privacyAgreed);
    }
    // 监听隐私协议同意
    agreePrivacyCheckbox.addEventListener('change', checkAuthorFormValidity);
    // 文件上传处理
    fileUploadArea.addEventListener('click', () => {
      paperFileInput.click();
    });
    paperFileInput.addEventListener('change', (e) => {
      if (e.target.files.length > 0) {
        const file = e.target.files[0];
        fileName.textContent = file.name;
        fileSize.textContent = formatFileSize(file.size);
        filePreview.classList.remove('hidden');
        checkAuthorFormValidity();
      }
    });
    removeFileBtn.addEventListener('click', () => {
      paperFileInput.value = '';
      filePreview.classList.add('hidden');
      checkAuthorFormValidity();
    });
    // 格式化文件大小
    function formatFileSize(bytes) {
      if (bytes === 0) return '0 Bytes';
      const k = 1024;
      const sizes = ['Bytes', 'KB', 'MB'];
      const i = Math.floor(Math.log(bytes) / Math.log(k));
      return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
    }
    // 验证码按钮处理
    getCodeBtn.addEventListener('click', () => {
      const phoneInput = document.getElementById('phone');
      const phone = phoneInput.value.trim();
      if (!phone || phone.length !== 11) {
        showToast('请输入有效的手机号码', 'error');
        return;
      }
      // 模拟发送验证码
      let countdown = 60;
      getCodeBtn.disabled = true;
      getCodeBtn.textContent = `重新发送(${countdown}s)`;
      const timer = setInterval(() => {
        countdown--;
        getCodeBtn.textContent = `重新发送(${countdown}s)`;
        if (countdown <= 0) {
          clearInterval(timer);
          getCodeBtn.disabled = false;
          getCodeBtn.textContent = '获取验证码';
        }
      }, 1000);
      // 调用后端接口发送验证码
      sendVerificationCode(phone);
    });
    // 步骤导航
    toStep2Btn.addEventListener('click', () => {
      goToStep(2);
    });
    backToStep1Btn.addEventListener('click', () => {
      goToStep(1);
    });
    backToStep1AltBtn.addEventListener('click', () => {
      goToStep(1);
    });
    toStep3Btn.addEventListener('click', () => {
      goToStep(3);
    });
    backToStep2Btn.addEventListener('click', () => {
      goToStep(2);
    });
    backToStep2AltBtn.addEventListener('click', () => {
      goToStep(2);
    });
    submitBtn.addEventListener('click', () => {
      // 收集表单数据
      const formData = collectFormData();
      // 提交表单数据到后端
      submitPreReview(formData)
        .then(response => {
          if (response.success) {
            // 显示提交成功页面
            document.getElementById('pre-review-code').textContent = response.preReviewCode;
            goToStep(4);
          } else {
            showToast(response.message || '提交失败，请稍后重试', 'error');
          }
        })
        .catch(error => {
          console.error('提交失败:', error);
          showToast('网络错误，请稍后重试', 'error');
        });
    });
    // 查看状态按钮
    checkStatusBtn.addEventListener('click', () => {
      const code = document.getElementById('pre-review-code').textContent;
      checkReviewStatus(code);
    });
    // 提交另一篇按钮
    submitAnotherBtn.addEventListener('click', () => {
      // 重置表单
      document.getElementById('paper-form').reset();
      document.getElementById('author-form').reset();
      paperFileInput.value = '';
      filePreview.classList.add('hidden');
      agreeTermsCheckbox.checked = false;
      agreePrivacyCheckbox.checked = false;
      // 重置按钮状态
      toStep2Btn.disabled = true;
      toStep3Btn.disabled = true;
      submitBtn.disabled = true;
      // 回到第一步
      goToStep(1);
    });
    // 切换到指定步骤
    function goToStep(stepNumber) {
      // 隐藏所有步骤
      stepElements.forEach(el => el.classList.add('hidden'));
      // 显示当前步骤
      let currentStep;
      switch(stepNumber) {
        case 1:
          currentStep = step1;
          progress1.style.width = '0%';
          updateStepIndicators(1);
          break;
        case 2:
          currentStep = step2;
          progress1.style.width = '100%';
          progress2.style.width = '0%';
          updateStepIndicators(2);
          break;
        case 3:
          currentStep = step3;
          progress1.style.width = '100%';
          progress2.style.width = '0%';
          updateStepIndicators(3);
          break;
        case 4:
          currentStep = step4;
          progress1.style.width = '100%';
          progress2.style.width = '100%';
          updateStepIndicators(4);
          break;
      }
      currentStep.classList.remove('hidden');
      // 滚动到顶部
      window.scrollTo({ top: 0, behavior: 'smooth' });
    }
    // 更新步骤指示器状态
    function updateStepIndicators(currentStep) {
      stepIndicators.forEach((indicator, index) => {
        indicator.classList.remove('step-active', 'step-completed', 'step-pending');
        if (index + 1 < currentStep) {
          indicator.classList.add('step-completed');
          indicator.innerHTML = '<i class="fa fa-check"></i>';
        } else if (index + 1 === currentStep) {
          indicator.classList.add('step-active');
          if (currentStep === 1) {
            indicator.innerHTML = '<i class="fa fa-file-text-o"></i>';
          } else if (currentStep === 2) {
            indicator.innerHTML = '<i class="fa fa-info-circle"></i>';
          } else if (currentStep === 3) {
            indicator.innerHTML = '<i class="fa fa-upload"></i>';
          } else if (currentStep === 4) {
            indicator.innerHTML = '<i class="fa fa-check"></i>';
          }
        } else {
          indicator.classList.add('step-pending');
        }
      });
    }
    // 收集表单数据
    function collectFormData() {
      // 收集论文信息
      const journalType = Array.from(document.getElementById('journal-type').selectedOptions).map(option => option.value);
      const paperTitle = document.getElementById('paper-title').value;
      const researchField = document.getElementById('research-field').value;
      const researchDirection = document.getElementById('research-direction').value;
      const paperType = document.getElementById('paper-type').value;
      const submissionCount = document.getElementById('submission-count').value;
      // 收集作者信息
      const authorName = document.getElementById('author-name').value;
      const wechatName = document.getElementById('wechat-name').value;
      const education = document.getElementById('education').value;
      const phone = document.getElementById('phone').value;
      const verifyCode = document.getElementById('verify-code').value;
      const identity = document.getElementById('identity').value;
      const title = document.getElementById('title').value;
      const purpose = document.getElementById('purpose').value;
      // 构建表单数据对象
      const formData = new FormData();
      formData.append('journalType', journalType.join(','));
      formData.append('paperTitle', paperTitle);
      formData.append('researchField', researchField);
      formData.append('researchDirection', researchDirection);
      formData.append('paperType', paperType);
      formData.append('submissionCount', submissionCount);
      formData.append('authorName', authorName);
      formData.append('wechatName', wechatName);
      formData.append('education', education);
      formData.append('phone', phone);
      formData.append('verifyCode', verifyCode);
      formData.append('identity', identity);
      formData.append('title', title);
      formData.append('purpose', purpose);
      // 添加论文文件
      if (paperFileInput.files.length > 0) {
        formData.append('paperFile', paperFileInput.files[0]);
      }
      return formData;
    }
    // 回到顶部按钮
    window.addEventListener('scroll', () => {
      if (window.pageYOffset > 300) {
        backToTopBtn.classList.remove('opacity-0', 'invisible');
        backToTopBtn.classList.add('opacity-100', 'visible');
      } else {
        backToTopBtn.classList.remove('opacity-100', 'visible');
        backToTopBtn.classList.add('opacity-0', 'invisible');
      }
    });
    backToTopBtn.addEventListener('click', () => {
      window.scrollTo({ top: 0, behavior: 'smooth' });
    });
    // 显示提示消息
    function showToast(message, type = 'info') {
      // 创建toast元素
      const toast = document.createElement('div');
      toast.className = `fixed top-4 right-4 px-6 py-3 rounded-lg shadow-lg z-50 transition-all-300 transform translate-x-full`;
      // 设置样式
      if (type === 'success') {
        toast.classList.add('bg-success', 'text-white');
        toast.innerHTML = `<i class="fa fa-check-circle mr-2"></i>${message}`;
      } else if (type === 'error') {
        toast.classList.add('bg-danger', 'text-white');
        toast.innerHTML = `<i class="fa fa-times-circle mr-2"></i>${message}`;
      } else {
        toast.classList.add('bg-primary', 'text-white');
        toast.innerHTML = `<i class="fa fa-info-circle mr-2"></i>${message}`;
      }
      // 添加到页面
      document.body.appendChild(toast);
      // 显示动画
      setTimeout(() => {
        toast.classList.remove('translate-x-full');
        toast.classList.add('translate-x-0');
      }, 10);
      // 3秒后隐藏
      setTimeout(() => {
        toast.classList.remove('translate-x-0');
        toast.classList.add('translate-x-full');
        // 移除元素
        setTimeout(() => {
          document.body.removeChild(toast);
        }, 300);
      }, 3000);
    }
    // 后端接口调用函数 - 发送验证码
    function sendVerificationCode(phone) {
      // 实际项目中替换为真实接口
      return new Promise((resolve) => {
        console.log(`发送验证码到手机: ${phone}`);
        // 模拟接口调用
        setTimeout(() => {
          showToast('验证码已发送，请注意查收', 'success');
          resolve({ success: true });
        }, 1000);
      });
    }
    // 后端接口调用函数 - 提交预审
    function submitPreReview(formData) {
      // 实际项目中替换为真实接口
      return new Promise((resolve) => {
        console.log('提交预审数据:', formData);
        // 模拟接口调用
        setTimeout(() => {
          // 生成随机预审编号
          const randomNum = Math.floor(1000 + Math.random() * 9000);
          const preReviewCode = `PR-${new Date().getFullYear()}${(new Date().getMonth() + 1).toString().padStart(2, '0')}${new Date().getDate().toString().padStart(2, '0')}-${randomNum}`;
          resolve({
            success: true,
            preReviewCode: preReviewCode
          });
        }, 1500);
      });
    }
    // 后端接口调用函数 - 查看预审状态
    function checkReviewStatus(code) {
      // 实际项目中替换为真实接口
      console.log(`查询预审状态，编号: ${code}`);
      showToast(`正在查询编号 ${code} 的预审状态`, 'info');
    }
    // 初始化
    window.addEventListener('DOMContentLoaded', () => {
      // 设置初始步骤
      goToStep(1);
      // 数字动画效果
      animateCounters();
    });
    // 数字动画效果
    function animateCounters() {
      const counters = [
        { id: 'counter1', target: 5000, suffix: '+' },
        { id: 'counter2', target: 300, suffix: '+' },
        { id: 'counter3', target: 98, suffix: '%' },
        { id: 'counter4', target: 10, suffix: '+' }
      ];
      counters.forEach(counter => {
        const element = document.getElementById(counter.id);
        const duration = 2000; // 动画持续时间（毫秒）
        const frameDuration = 1000 / 60; // 每帧持续时间
        const totalFrames = Math.round(duration / frameDuration);
        let frame = 0;
        const startCount = 0;
        const valueIncrement = (counter.target - startCount) / totalFrames;
        const animate = () => {
          frame++;
          const currentCount = Math.round(startCount + valueIncrement * frame);
          if (frame <= totalFrames) {
            element.textContent = currentCount + counter.suffix;
            requestAnimationFrame(animate);
          } else {
            element.textContent = counter.target + counter.suffix;
          }
        };
        // 当元素进入视口时开始动画
        const observer = new IntersectionObserver((entries) => {
          entries.forEach(entry => {
            if (entry.isIntersecting) {
              animate();
              observer.disconnect();
            }
          });
        });
        observer.observe(element);
      });
    }
  </script>
</body>
</html>
EOF

# 5. 创建后端 app.py
cat > app.py << 'EOF'
from flask import Flask, request, jsonify, send_from_directory
from flask_cors import CORS
import os
import time
import random
import uuid

app = Flask(__name__, static_folder='.')
CORS(app)

verification_codes = {}

@app.route('/')
def serve_frontend():
    return send_from_directory('.', 'index.html')

@app.route('/<path:path>')
def static_files(path):
    return send_from_directory('.', path)

@app.route('/api/send-code', methods=['POST'])
def send_code():
    phone = request.json.get('phone')
    if not phone or len(phone) != 11 or not phone.isdigit():
        return jsonify({"success": False, "message": "手机号格式错误"}), 400
    code = str(random.randint(100000, 999999))
    verification_codes[phone] = {'code': code, 'expires': time.time() + 300}
    print(f"[验证码] 手机号: {phone}, 验证码: {code}")
    return jsonify({"success": True, "message": "验证码已发送（服务器日志可查）"})

@app.route('/api/submit-pre-review', methods=['POST'])
def submit_pre_review():
    phone = request.form.get('phone')
    verify_code = request.form.get('verifyCode')
    if not phone or phone not in verification_codes:
        return jsonify({"success": False, "message": "验证码错误"}), 400
    stored = verification_codes[phone]
    if stored['code'] != verify_code or time.time() > stored['expires']:
        return jsonify({"success": False, "message": "验证码已过期"}), 400

    file = request.files.get('paperFile')
    if file:
        filename = f"uploads/{uuid.uuid4().hex}_{file.filename}"
        os.makedirs("uploads", exist_ok=True)
        file.save(filename)
        print(f"[文件已保存] {filename}")

    today = time.strftime("%Y%m%d")
    rand = random.randint(1000, 9999)
    pre_code = f"PR-{today}-{rand}"
    print("[提交成功]", dict(request.form))
    return jsonify({"success": True, "preReviewCode": pre_code})

@app.route('/api/check-status/<code>')
def check_status(code):
    status = "approved" if random.random() < 0.98 else "rejected"
    return jsonify({
        "success": True,
        "code": code,
        "status": status,
        "paperTitle": "示例论文",
        "message": "预审通过" if status == "approved" else "预审未通过"
    })

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
EOF

# 6. 安装 Python 依赖
pip3 install flask flask-cors gunicorn

# 7. 创建 systemd 服务（开机自启）
cat > /etc/systemd/system/tibi-pre-review.service << EOF
[Unit]
Description=Tibi Pre-Review System
After=network.target

[Service]
User=root
WorkingDirectory=/var/www/tibi-pre-review
ExecStart=/usr/local/bin/gunicorn -w 2 -b 127.0.0.1:5000 app:app
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# 8. 启动服务
systemctl daemon-reexec
systemctl enable tibi-pre-review
systemctl start tibi-pre-review

# 9. 配置 Nginx
cat > /etc/nginx/sites-available/tibi << 'EOF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

ln -sf /etc/nginx/sites-available/tibi /etc/nginx/sites-enabled/default
nginx -t && systemctl restart nginx

# 10. 配置防火墙
ufw allow 80/tcp
ufw --force enable

# 11. 完成
PUBLIC_IP=$(curl -s https://api.ipify.org)
echo ""
echo "✅ 部署成功！"
echo "🌐 请在浏览器中访问：http://$PUBLIC_IP"
echo "📁 项目目录：/var/www/tibi-pre-review"
echo "📄 日志查看：journalctl -u tibi-pre-review -f"
echo ""