/**
 * Excitement Banner model
 *
 * @author KHUSAB
 */

Ext.define('CapsPay.model.eor.ExcitementBanner', {
    extend: 'Ext.data.Model',
    idProperty: 'systemStatusId',
    fields: [{
        name: 'systemStatusId',
        type: 'int'
    }, {
        name: 'excitmentBannerMessage',
        type: 'string'
    }, {
        name: 'userId',
        type: 'string'
    }, {
        name: 'updateCount',
        type: 'int'
    }, {
        name: 'updateDatetime',
        type: 'date',
        convert: function (v, record) {
            return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
        }
    }]
});