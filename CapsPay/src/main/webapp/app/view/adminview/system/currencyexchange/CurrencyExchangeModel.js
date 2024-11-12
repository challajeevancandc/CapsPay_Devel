Ext.define('CapsPay.view.adminview.system.currencyexchange.CurrencyExchangeModel', {
    extend : 'Ext.app.ViewModel',
    alias : 'viewmodel.system-currencyexchange-viewmodel',
    requires : ['CapsPay.model.system.CurrencyExchange','CapsPay.model.system.IsoCountry'],
    stores : {
        currencyExchangRateComboList : {
            type : 'store',
            model : 'CapsPay.model.system.CurrencyExchange',
            autoLoad : true,
            proxy : {
                type : 'ajax',
                url : 'currencyExchangeController/currencyExchangRateComboList',
                reader : {
                    type : 'json',
                    rootProperty : 'data'
                }
            }
        },
        countryComboList : {
            type : 'store',
            model : 'CapsPay.model.system.IsoCountry',
            autoLoad : true,
            proxy : {
                type : 'ajax',
                url : 'currencyExchangeController/countryComboList',
                reader : {
                    type : 'json',
                    rootProperty : 'data'
                }
            }
        }
    }
});