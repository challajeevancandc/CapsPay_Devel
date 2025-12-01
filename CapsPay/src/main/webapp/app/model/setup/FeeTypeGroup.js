Ext.define('CapsPay.model.setup.FeeTypeGroup', {
    extend: 'Ext.data.Model',
    fields: [
        { name: 'feeTypeGroupId', type: 'int' },
        { name: 'feeTypeId', type: 'int' },
        { name: 'feeType', type: 'string' },
        { name: 'description', type: 'string' },
        { name: 'deleted', type: 'int', defaultValue: 0, mapping: 'isDeleted' },
        { name: 'isDeleted', type: 'int', defaultValue: 0 },
        { name: 'updateCount', type: 'int', defaultValue: 0 },
        { name: 'createDatetime', type: 'date', dateFormat: 'Y-m-d H:i:s',
          convert: function(v){
            if(!v) return null; if(Ext.isDate(v)) return v;
            return Ext.Date.parse(v,'Y-m-d H:i:s') || Ext.Date.parse(v,'c') || new Date(v);
          }
        },
        { name: 'createUser', type: 'int' },
        { name: 'updateDatetime', type: 'date', dateFormat: 'Y-m-d H:i:s',
          convert: function(v){
            if(!v) return null; if(Ext.isDate(v)) return v;
            return Ext.Date.parse(v,'Y-m-d H:i:s') || Ext.Date.parse(v,'c') || new Date(v);
          }
        },
        { name: 'updateUser', type: 'int' }
    ],
    idProperty: 'feeTypeGroupId',
    proxy: {
        type: 'ajax',
        api: {
            read: 'feeTypeGroupController/getFeeTypeGroupList'
        },
        reader: {
            type: 'json',
            rootProperty: 'data',
            successProperty: 'success'
        },
        writer: {
            type: 'json',
            writeAllFields: false
        }
    }
});
