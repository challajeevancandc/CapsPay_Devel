/**
 * setup union holiday model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.UnionHoliday', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'idUnionHoliday'
	}, {
		name : 'holidayCode'
	}, {
		name : 'holidayName'
	}, {
		name : 'idContract'
	}, {
		name : 'idUnionLocal'
	}, {
		name : 'idHolidayDef'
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