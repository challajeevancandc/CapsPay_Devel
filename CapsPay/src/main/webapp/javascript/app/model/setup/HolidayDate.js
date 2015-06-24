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
		name : 'updateDateTime'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateCount'
	}, {
		name : 'deleted'
	} ]

});