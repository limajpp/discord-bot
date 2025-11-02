import Config
import Dotenvy

source!([
  ".env",
  System.get_env()
])

config :nostrum,
  token: env!("DISCORD_BOT_TOKEN", :string!)
