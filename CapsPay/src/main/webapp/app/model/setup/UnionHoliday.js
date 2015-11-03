/**
 * setup union holiday model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.UnionHoliday', {
	extend : 'Ext.data.Model',
	idProperty : 'unionHolidayId',
	fields : [
			{
				name : 'unionHolidayId',
				type : 'int'
			},
			{
				name : 'holidayDefinitionId',
				type : 'int'
			},
			{
				name : 'holidayCode',
				type : 'string'
			},
			{
				name : 'holidayName',
				type : 'string'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'unionLocalId',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});