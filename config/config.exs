import Config

config :nostrum,
  gateway_intents: :all

import_config "#{config_env()}.exs"
