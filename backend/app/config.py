from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    db_host: str
    db_port: int = 5432
    db_name: str = "postgres"
    db_user: str = "postgres"
    db_password: str

    # Admin login. Writes stay open until require_auth is turned on, so the
    # Admin App keeps working while the login screen is still being built.
    require_auth: bool = False
    jwt_secret: str = "dev-secret-change-me"
    token_hours: int = 12

    @property
    def database_url(self) -> str:
        return (
            f"postgresql+asyncpg://{self.db_user}:{self.db_password}"
            f"@{self.db_host}:{self.db_port}/{self.db_name}?ssl=require"
        )


settings = Settings()
