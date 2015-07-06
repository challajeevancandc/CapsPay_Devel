/**
 * Admin's setup - Contract Union Schedule Occupation Scale model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionScheduleOccupationScale', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'prod'
			},
			{
				name : 'idScheduleOccupation'
			},
			{
				name : 'scaleRate'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'rateUnits'
			},
			{
				name : 'distantScaleRate'
			},
			{
				name : 'hourlyScaleRate'
			},
			{
				name : 'hourlyOTScaleRate'
			},
			{
				name : 'contractType'
			},
			{
				name : 'prodFee'
			},
			{
				name : 'prodFeeUnits'
			},
			{
				name : 'distantHourlyScaleRate'
			},
			{
				name : 'distantHourlyOtRate'
			},
			{
				name : 'distantProdFee' 
			},
			{
				name : 'benefitHourlyScaleRate' 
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