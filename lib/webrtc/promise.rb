# frozen_string_literal: true

require 'concurrent-ruby'

module WebRTC
  class Promise
    def initialize(&block)
      @future = Concurrent::Promises.future(&block)
    end

    def self.resolve(value)
      new { value }
    end

    def self.reject(error)
      promise = allocate
      promise.instance_variable_set(:@future, Concurrent::Promises.rejected_future(error))
      promise
    end

    def then(&block)
      new_promise = Promise.allocate
      new_promise.instance_variable_set(:@future, @future.then(&block))
      new_promise
    end

    def catch(&block)
      new_promise = Promise.allocate
      new_promise.instance_variable_set(:@future, @future.rescue(&block))
      new_promise
    end

    def finally(&block)
      new_promise = Promise.allocate
      new_promise.instance_variable_set(:@future, @future.on_resolution { block.call })
      new_promise
    end

    def await(timeout = nil)
      if timeout
        @future.value!(timeout)
      else
        @future.value!
      end
    end

    def pending?
      @future.pending?
    end

    def fulfilled?
      @future.fulfilled?
    end

    def rejected?
      @future.rejected?
    end
  end
end
