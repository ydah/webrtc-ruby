# frozen_string_literal: true

module WebRTC
  class CurrentTaskQueueFactory
    def create
      self
    end
  end

  class PeerConnectionFactory
    attr_reader :task_queue_factory

    def initialize(task_queue_factory: CurrentTaskQueueFactory.new, default_configuration: nil)
      @task_queue_factory = task_queue_factory
      @default_configuration = default_configuration
    end

    def create_peer_connection(configuration = nil)
      RTCPeerConnection.new(configuration || @default_configuration, factory: self)
    end
  end

  class << self
    def create_modular_peer_connection_factory(task_queue_factory: CurrentTaskQueueFactory.new)
      PeerConnectionFactory.new(task_queue_factory: task_queue_factory)
    end
  end
end
