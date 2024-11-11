/**
 * System's Country Model
 *
 * @author KHUSAB
 */

Ext.define('CapsPay.model.system.IsoCountry', {
    extend : 'Ext.data.Model',
    idProperty : 'isoCountryId',
    fields : [{
        name : 'isoCountryId',
        defaultValue : 0,
        type : 'int'
    }, {
        name : 'country',
        type : 'string'
    } ,{
        name : 'currencyType',
        type : 'string'
    }]
});