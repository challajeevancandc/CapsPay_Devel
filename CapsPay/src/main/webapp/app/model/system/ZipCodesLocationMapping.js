/**
 * System's ZipCodes model
 *
 * @author Sh@un
 */

Ext.define('CapsPay.model.system.ZipCodesLocationMapping', {
    extend : 'Ext.data.Model',
    idProperty : 'zipCodesLocationId',
    fields : [{
        name : 'zipCodesLocationId',
        defaultValue : 0,
        type : 'int'
    }, {
        name : 'zipCodeId',
        type : 'int'
    }, {
        name : 'state',
        type : 'string'
    }, {
        name : 'locationId',
        type : 'int'
    }, {
        name : 'locationState',
        type : 'string'
    }, {
        name : 'locationCode',
        type : 'string'
    }, {
        name : 'locationName',
        type : 'string'
    }, {
        name : 'zipCode',
        type : 'string'
    }, {
        name : 'deleted',
        type : 'int'
    }, {
        name : 'updateCount',
        type : 'int'
    }, {
        name : 'updateUser',
        type : 'int'
    }, {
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