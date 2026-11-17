// Trade codes for debuging projects outside MQL5, i just like them because they are enough to properly explain multiple scenarios.
// Official MQL 5 documentation: https://www.mql5.com/en/docs/constants/errorswarnings/errorcodes

struct MQLReturnCodes{
    int TRADE_RETCODE_REQUOTE             = 10004; // Requote
    int TRADE_RETCODE_REJECT              = 10006; // Request rejected
    int TRADE_RETCODE_CANCEL              = 10007; // Request canceled by trader
    int TRADE_RETCODE_PLACED              = 10008; // Order placed
    int TRADE_RETCODE_DONE                = 10009; // Request completed
    int TRADE_RETCODE_DONE_PARTIAL        = 10010; // Only part of the request was completed
    int TRADE_RETCODE_ERROR               = 10011; // Request processing error
    int TRADE_RETCODE_TIMEOUT             = 10012; // Request canceled by timeout
    int TRADE_RETCODE_INVALID             = 10013; // Invalid request
    int TRADE_RETCODE_INVALID_VOLUME      = 10014; // Invalid volume in the request
    int TRADE_RETCODE_INVALID_PRICE       = 10015; // Invalid price in the request
    int TRADE_RETCODE_INVALID_STOPS       = 10016; // Invalid stops in the request
    int TRADE_RETCODE_TRADE_DISABLED      = 10017; // Trade is disabled
    int TRADE_RETCODE_MARKET_CLOSED       = 10018; // Market is closed
    int TRADE_RETCODE_NO_MONEY            = 10019; // Not enough money
    int TRADE_RETCODE_PRICE_CHANGED       = 10020; // Prices changed
    int TRADE_RETCODE_PRICE_OFF           = 10021; // No quotes to process the request
    int TRADE_RETCODE_INVALID_EXPIRATION  = 10022; // Invalid order expiration
    int TRADE_RETCODE_ORDER_CHANGED       = 10023; // Order state changed
    int TRADE_RETCODE_TOO_MANY_REQUESTS   = 10024; // Too frequent requests
    int TRADE_RETCODE_NO_CHANGES          = 10025; // No changes in request
    int TRADE_RETCODE_SERVER_DISABLES_AT  = 10026; // Autotrading disabled by server
    int TRADE_RETCODE_CLIENT_DISABLES_AT  = 10027; // Autotrading disabled by client terminal
    int TRADE_RETCODE_LOCKED              = 10028; // Request locked for processing
    int TRADE_RETCODE_FROZEN              = 10029; // Order or position frozen
    int TRADE_RETCODE_INVALID_FILL        = 10030; // Invalid order filling type
    int TRADE_RETCODE_CONNECTION          = 10031; // No connection with trade server
    int TRADE_RETCODE_ONLY_REAL           = 10032; // Operation allowed only for live accounts
    int TRADE_RETCODE_LIMIT_ORDERS        = 10033; // Pending order limit reached
    int TRADE_RETCODE_LIMIT_VOLUME        = 10034; // Symbol volume limit reached
    int TRADE_RETCODE_INVALID_ORDER       = 10035; // Incorrect or prohibited order type
    int TRADE_RETCODE_POSITION_CLOSED     = 10036; // Position already closed
    int TRADE_RETCODE_INVALID_CLOSE_VOLUME = 10038; // Invalid close volume
    int TRADE_RETCODE_CLOSE_ORDER_EXIST   = 10039; // Close order already exists
    int TRADE_RETCODE_LIMIT_POSITIONS     = 10040; // Position limit reached
    int TRADE_RETCODE_REJECT_CANCEL       = 10041; // Pending order activation rejected
    int TRADE_RETCODE_LONG_ONLY           = 10042; // Only long positions allowed
    int TRADE_RETCODE_SHORT_ONLY          = 10043; // Only short positions allowed
    int TRADE_RETCODE_CLOSE_ONLY          = 10044; // Only position closing allowed
    int TRADE_RETCODE_FIFO_CLOSE          = 10045; // FIFO closing rule enforced
    int TRADE_RETCODE_HEDGE_PROHIBITED    = 10046; // Opposite positions prohibited
};

