/**
 * Admin's setup - Contract Union Schedule Occupation Scale model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionScheduleOccupationScale', {
	extend : 'Ext.data.Model',
	idProperty : 'contractUnionScheduleOccupationScaleId',
	fields : [
			{
				name : 'contractUnionScheduleOccupationScaleId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
			},
			{
				name : 'prod',
				type : 'string'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'scaleRate',
				type : 'float'
			},
			{
				name : 'distantScaleRate',
				type : 'float'
			},
			{
				name : 'rateUnits',
				type : 'string'
			},
			{
				name : 'hourlyScaleRate',
				type : 'float'
			},
			{
				name : 'distantHourlyScaleRate',
				type : 'float'
			},
			{
				name : 'benefitHourlyScaleRate',
				type : 'float' 
			},
			{
				name : 'hourlyScaleOtRate',
				type : 'float'
			},
			{
				name : 'distantHourlyScaleOtRate',
				type : 'float'
			},
			{
				name : 'scaleProdFee',
				type : 'float'
			},
			{
				name : 'distantScaleProdFee',
				type : 'float' 
			},
			{
				name : 'scaleProdFeeUnits',
				type : 'string'
			},
			{
				name : 'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'importDatetime',
				type : 'date'
			},
			{
				name : 'importFileName',
				type : 'string'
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});