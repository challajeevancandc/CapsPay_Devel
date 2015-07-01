/**
 * setup - w/c group details model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.WcGroupDetail', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'state'
	}, {
		name : 'wcCode'
	}, {
		name : 'basedOnHours'
	}, {
		name : 'excludeCorps'
	}, {
		name : 'rate'
	}, {
		name : 'limit'
	}, {
		name : 'effectiveDate'
	}, {
		name : 'IdWcState'
	}, {
		name : 'IdWcCode'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateCount'
	}, {
		name : 'deleted'
	}, {
		name:'updateDatetime',
    	type: 'date', convert:function(v,record){
    		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
           }
    } ]

});