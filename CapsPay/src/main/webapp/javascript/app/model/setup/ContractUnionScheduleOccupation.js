/**
 * Admin's setup - Contract Union Schedule Occupation model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionScheduleOccupation', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idSchedule'
			},
			{
				name : 'description'
			},
			{
				name : 'occCode'
			},
			{
				name : 'gtyDays'
			},
			{
				name : 'gtyHours'
			},
			{
				name : 'distGtyHours'
			},
			{
				name : 'distGtyDays'
			},
			{
				name : 'amOccCode'
			},
			{
				name : 'isCalcProdFee'
			},
			{
				name : 'wcompCode'
			},
			{
				name : 'wcompOverride'
			},
			{
				name : 'unionOccupationCode'
			},
			{
				name : 'isActive'
			},
			{
				name : 'isTalent'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'deleted'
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