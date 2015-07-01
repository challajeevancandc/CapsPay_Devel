/**
 * setup holiday date model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.HolidayDate', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'idHolidayDate'
	}, {
		name : 'holidayCode'
	}, {
		name : 'holidayName'
	}, {
		name : 'holidayDate'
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