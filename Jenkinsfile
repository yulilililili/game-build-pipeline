pipeline {
  agent any

  stages {
    stage('Checkout') {
      steps {
        echo '阶段 1：确认拉下来的代码版本'
        bat 'git log --oneline -1'
      }
    }

    stage('Asset Check') {
      steps {
        echo '阶段 2：运行资源规范检查'
        bat 'D:\\Git\\usr\\bin\\bash.exe scripts/check_assets.sh Assets_ok 1'
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'reports/asset_check_report.txt', allowEmptyArchive: true
    }
    success { echo '结果：资源检查通过' }
    failure { echo '结果：构建被阻断，去 Console Output 找第一个 [ERROR]' }
  }
}
