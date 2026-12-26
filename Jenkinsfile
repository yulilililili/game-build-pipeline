// 阶段二：由 Jenkins 从 GitHub 拉取本文件后自动执行
// 所有路径都是相对仓库根目录的，换机器/换目录也不用改
pipeline {
  agent any

  stages {
    stage('Checkout') {
      steps {
        echo '=== 阶段 1：确认拉下来的代码版本 ==='
        bat 'git log --oneline -1'
      }
    }

    stage('Asset Check') {
      steps {
        echo '=== 阶段 2：运行资源规范检查 ==='
        // Windows 上 Jenkins 没有 bash 到 PATH，用 Git Bash 的绝对路径调用解释器
        bat '"D:\\work buddy\\WorkBuddy\\versions\\5.13.2\\resources\\vendor\\PortableGit\\usr\\bin\\bash.exe" scripts/check_assets.sh Assets_ok 1'
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'reports/asset_check_report.txt', allowEmptyArchive: true
    }
    success { echo '=== 结果：资源检查通过 ===' }
    failure { echo '=== 结果：构建被阻断，去 Console Output 找第一个 [ERROR] ===' }
  }
}
