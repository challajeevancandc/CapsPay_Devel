/**
 * setup union model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.Union', {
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
		name : 'nonUnion'
	}, {
		name : 'allowPremiumOT'
	}, {
		name : 'city'
	}, {
		name : 'state'
	}, {
		name : 'zip'
	}, {
		name : 'country'
	}, {
		name : 'phone1'
	}, {
		name : 'phone1'
	}, {
		name : 'fax'
	}, {
		name : 'email'
	}, {
		name : 'address1'
	}, {
		name : 'address2'
	}, {
		name : 'checkMemo'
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