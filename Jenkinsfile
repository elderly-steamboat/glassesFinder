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

        // PR builds into main only: list the files this PR changes.
        // Not branch 'main': a PR build's BRANCH_NAME is PR-<n>, so that never
        // matches here. changeRequest checks CHANGE_TARGET (the PR's base).
        stage('Changed files') {
            when {
                changeRequest target: 'main'
            }
            steps {
                sh 'git diff --name-only "origin/$CHANGE_TARGET...HEAD"'
            }
        }

        // main builds only (after a merge). A real pipeline would sign or
        // publish here; the nightly already does that, so the lab only echoes.
        stage('Main only') {
            when {
                branch 'main'
            }
            steps {
                echo "main build ${env.BUILD_NUMBER}: the nightly will pick up ${env.GIT_COMMIT}"
            }
        }

        // Tag builds only, for tags like v1.2.3: release notes since the
        // previous tag, kept as an artifact.
        stage('Release notes') {
            when {
                tag pattern: 'v\\d+\\.\\d+\\.\\d+', comparator: 'REGEXP'
            }
            steps {
                sh '''
                    PREVIOUS=$(git describe --tags --abbrev=0 "$TAG_NAME^" 2>/dev/null || true)
                    RANGE=${PREVIOUS:+$PREVIOUS..}$TAG_NAME
                    {
                        echo "GlassesFinder $TAG_NAME"
                        echo
                        git log --no-merges --format='- %s' "$RANGE"
                    } > release-notes.txt
                    cat release-notes.txt
                '''
                archiveArtifacts artifacts: 'release-notes.txt'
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
