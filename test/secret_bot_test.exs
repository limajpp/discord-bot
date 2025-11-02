defmodule SecretBotTest do
  use ExUnit.Case
  doctest SecretBot

  test "greets the world" do
    assert SecretBot.hello() == :world
  end
end
