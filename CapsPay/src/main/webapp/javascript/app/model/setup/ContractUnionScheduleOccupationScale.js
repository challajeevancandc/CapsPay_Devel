/**
 * Admin's setup - Contract Union Schedule Occupation Scale model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionScheduleOccupationScale', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'prod',
				type : 'string'
			},
			{
				name : 'idScheduleOccupation',
				type : 'int'
			},
			{
				name : 'scaleRate',
				type : 'float'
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
				name : 'rateUnits',
				type : 'float'
			},
			{
				name : 'distantScaleRate',
				type : 'float'
			},
			{
				name : 'hourlyScaleRate',
				type : 'float'
			},
			{
				name : 'hourlyOTScaleRate',
				type : 'float'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'prodFee',
				type : 'float'
			},
			{
				name : 'prodFeeUnits',
				type : 'float'
			},
			{
				name : 'distantHourlyScaleRate',
				type : 'float'
			},
			{
				name : 'distantHourlyOtRate',
				type : 'float'
			},
			{
				name : 'distantProdFee',
				type : 'float' 
			},
			{
				name : 'benefitHourlyScaleRate',
				type : 'float' 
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