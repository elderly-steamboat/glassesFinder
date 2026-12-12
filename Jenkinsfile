// PR gate: unit tests on every pull request, run through fastlane (lane: test).
pipeline {
    // Any agent labelled ios (ios-agent today), not a node name, so a second
    // Mac with the same label can take PR builds too.
    agent { label 'ios' }

    options {
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
        // A new push to a PR (for example, rebasing a stacked PR after its base
        // merges) aborts that PR's running or queued build. Stale builds for
        // replaced commits no longer pile up in the queue and block merges.
        disableConcurrentBuilds(abortPrevious: true)
    }

    environment {
        // Homebrew Ruby and Bundler; Jenkins' launchd PATH doesn't include them
        PATH = "/opt/homebrew/opt/ruby/bin:/opt/homebrew/bin:${env.PATH}"
        // fastlane needs a UTF-8 locale; CI=true makes it non-interactive
        LC_ALL = 'en_US.UTF-8'
        LANG   = 'en_US.UTF-8'
        CI     = 'true'
        FASTLANE_SKIP_UPDATE_CHECK = '1'
        FASTLANE_HIDE_CHANGELOG    = '1'
        FASTLANE_OPT_OUT_USAGE     = 'YES'
        // Caches live on the agent, under its user's home, not in JENKINS_HOME
        // (the controller's folder, which exists on no other build machine).
        // Gems (fastlane and its dependencies) installed once, shared by all jobs
        BUNDLE_PATH = "${env.HOME}/ci-cache/bundle"
        // SwiftPM's repository cache, shared by every PR build and the nightly.
        // A new PR's workspace starts empty; without this it clones Alamofire and
        // Kingfisher from GitHub (75-97 s measured). With it, checkouts are copied
        // from the local cache (about 3 s). SwiftPM locks the cache, so PR builds
        // running in parallel can share it.
        SPM_PACKAGE_CACHE = "${env.HOME}/ci-cache/spm-repositories"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        // Lab: shows which multibranch variables Jenkins sets for a PR, a branch
        // and a tag build. Unset variables print null.
        stage('Branch info') {
            steps {
                echo """BRANCH_NAME=${env.BRANCH_NAME}
CHANGE_ID=${env.CHANGE_ID}
CHANGE_TARGET=${env.CHANGE_TARGET}
CHANGE_BRANCH=${env.CHANGE_BRANCH}
TAG_NAME=${env.TAG_NAME}"""
            }
        }

        stage('Install fastlane') {
            steps {
                // Gemfile.lock pins the fastlane version. SDKROOT: native gem
                // extensions don't find the macOS headers without it (Xcode 27).
                sh '''
                    export SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
                    mkdir -p "$SPM_PACKAGE_CACHE"
                    bundle install --quiet
                    xcodebuild -version
                    bundle exec fastlane --version | grep '^fastlane [0-9]'
                '''
            }
        }

        stage('Test') {
            steps {
                sh 'bundle exec fastlane test'
            }
        }

        // PR builds only: list the files this PR changes against its target.
        // Lab step 1 (the trap): branch 'main' looks right but never matches a
        // PR build, because a PR build's BRANCH_NAME is PR-<n>.
        stage('Changed files') {
            when {
                branch 'main'
            }
            steps {
                sh 'git diff --name-only "origin/$CHANGE_TARGET...HEAD"'
            }
        }
    }

    post {
        always {
            junit testResults: 'build/test-output/report.junit', allowEmptyResults: true
            // .xcresult is a directory; zip it so it archives as one file
            sh '''
                if [ -d build/test-output/GlassesFinder.xcresult ]; then
                    cd build/test-output && zip -qr GlassesFinder.xcresult.zip GlassesFinder.xcresult
                fi
            '''
            archiveArtifacts artifacts: 'build/test-output/report.html, build/test-output/GlassesFinder.xcresult.zip',
                             allowEmptyArchive: true
        }
    }
}
