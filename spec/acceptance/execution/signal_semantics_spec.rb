require_relative "../../spec_helper"

RSpec.describe "child signal semantics" do
  include ExecutorHarness

  it "preserves the default SIGPIPE disposition" do
    with_executor do
      with_connected_port do |master|
        events = run_request(
          master, id: "sigpipe-default",
          executable: "/bin/sh",
          args: ["-c", "kill -PIPE $$; printf survived"]
        )
        expect(events).to finish_with(
          exit_code: 128 + Signal.list.fetch("PIPE"),
          timed_out: false, request_id: "sigpipe-default"
        )
      end
    end
  end
end
