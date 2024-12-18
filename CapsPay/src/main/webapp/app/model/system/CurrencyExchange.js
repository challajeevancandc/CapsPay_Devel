/**
 * System's Currency Exchange Model
 *
 * @author KHUSAB
 */

Ext.define('CapsPay.model.system.CurrencyExchange', {
    extend : 'Ext.data.Model',
    idProperty : 'currencyExchangeRateId',
    fields : [{
        name : 'currencyExchangeRateId',
        defaultValue : 0,
        type : 'int'
    }, {
        name : 'isoCountryId',
        type : 'int'
    }, {
        name : 'isoCountry',
        type : 'string'
    } ,{
        name : 'currencyType',
        type : 'string'
    }, {
        name : 'exchangeRate',
        type : 'float',
        convert: function(value) {
            return parseFloat(value).toFixed(2);
        }
    },{
        name : 'versusIsoCountryId',
        type : 'int'
    }, {
        name : 'versusIsoCountry',
        type : 'string'
    }, {
        name : 'versusCountryCurrencyType',
        type : 'string'
    },{
        name : 'updateUser',
        type : 'int'
    },{
        name : 'userId',
        type : 'string'
    }, {
        name : 'updateDatetime',
        type : 'date',
        convert : function(v, record) {
            return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
        }
    }]
});