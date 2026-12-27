#!/usr/bin/env bash
set -o errexit

bundle install
bundle exec rails assets:precompile
bundle exec rake assets:clean
bundle exec rake db:migrate keep_alive:schedule