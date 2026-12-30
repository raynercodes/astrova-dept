"""Custom errors, so every failure leaves the API in the same JSON shape."""


class AstrovaError(Exception):
    """Base class for errors we raise on purpose."""

    status_code: int = 400
    code: str = "bad_request"

    def __init__(self, message: str) -> None:
        super().__init__(message)
        self.message = message


class NotFoundError(AstrovaError):
    status_code = 404
    code = "not_found"


class UnauthorizedError(AstrovaError):
    status_code = 401
    code = "unauthorized"


class InvalidInputError(AstrovaError):
    status_code = 422
    code = "invalid_request"


class ServiceUnavailableError(AstrovaError):
    status_code = 503
    code = "unavailable"


class AccountExistsError(AstrovaError):
    status_code = 409
    code = "account_not_created"


class TooManyAttemptsError(AstrovaError):
    status_code = 429
    code = "too_many_attempts"


class TooYoungError(AstrovaError):
    status_code = 403
    code = "too_young"
