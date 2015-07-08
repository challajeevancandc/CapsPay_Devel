/**
 * Admin's setup - Category Type model
 * @author svangara
 */

Ext.define('CapsPay.model.setup.CategoryType', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'ideor'
	}, {
		name:'catType',
	}, {
		name : 'description'
	}, {
		name : 'updateCount'
	}, {
		name : 'updateUser'
	}, {
		name : 'deleted'
	}, {
		name:'updateDatetime',
    	type: 'date', convert:function(v,record){
    		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
           }
    },{
		name : 'catTypeDes',
		type : 'string',
		convert : function(v, record) {
			return record.get('catType') + ' - '
					+ record.get('description')
		}
	} ]

});