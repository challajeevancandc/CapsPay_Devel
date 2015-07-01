/**
 * setup contract-union model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnion', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'unionId'
	}, {
		name : 'description'
	}, {
		name : 'parentUnion'
	}, {
		name : 'idContract'
	}, {
		name : 'idUnionLocal'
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
    } ]

});