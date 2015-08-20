/**
 * Admin's setup - Contract Union Schedule Occupation model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionScheduleOccupation', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idSchedule',
				type : 'int'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'occCode',
				type : 'string'
			},
			{
				name : 'gtyDays',
				type : 'int'
			},
			{
				name : 'gtyHours',
				type : 'float'
			},
			{
				name : 'distGtyHours',
				type : 'float'
			},
			{
				name : 'distGtyDays',
				type : 'int'
			},
			{
				name : 'amOccCode',
				type : 'string'
			},
			{
				name : 'isCalcProdFee',
				type : 'int'
			},
			{
				name : 'wcompCode',
				type : 'string'
			},
			{
				name : 'wcompOverride',
				type : 'string'
			},
			{
				name : 'unionOccupationCode',
				type : 'string'
			},
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'isTalent',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]

});