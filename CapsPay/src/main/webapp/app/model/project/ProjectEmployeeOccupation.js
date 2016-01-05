Ext.define('CapsPay.model.project.ProjectEmployeeOccupation', {
	extend : 'Ext.data.Model',
	idProperty : 'projectEmployeeOccupationId',
	fields : [
			/* Project Employees model for grid store */
			{
				name : 'projectEmployeeOccupationId',
				type : 'int'
			},
			{
				name : 'projectEmployeeId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
			},
			{
				name : 'occupationCode',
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
				name : 'payRate',
				type : 'float'
			},
			{
				name : 'distantPayRate',
				type : 'float'
			},
			{
				name : 'rateUnits',
				type : 'string'
			},
			{
				name : 'hourlyPayRate',
				type : 'float'
			},
			{
				name : 'distantHourlyPayRate',
				type : 'float'
			},
			{
				name : 'isPayPremiumOT',
				type : 'bool'
			},
			{
				name : 'payPremiumOTBasedOn',
				type : 'float'
			},
			{
				name : 'distantPayPremiumOTBasedOn',
				type : 'float'
			},
			{
				name : 'hourlyOTRate',
				type : 'float'
			},
			{
				name : 'distantHourlyOTRate',
				type : 'float'
			},
			{
				name : 'minimumCallHours',
				type : 'float'
			},
			{
				name : 'guaranteeHours',
				type : 'float'
			},
			{
				name : 'distantGuaranteeHours',
				type : 'float'
			},
			{
				name : 'guaranteeDays',
				type : 'int'
			},
			{
				name : 'distantGuaranteeDays',
				type : 'int'
			},
			{
				name : 'productionFee',
				type : 'float'
			},
			{
				name : 'distantProductionFee',
				type : 'float'
			},
			{
				name : 'productionFeeCap',
				type : 'float'
			},
			{
				name : 'distantProductionFeeCap',
				type : 'float'
			},
			{
				name : 'productionFeeUnits',
				type : 'string'
			},
			{
				name : 'tk1Default',
				type : 'string'
			},
			{
				name : 'tk2Default',
				type : 'string'
			},
			{
				name : 'tk3Default',
				type : 'string'
			},
			{
				name : 'tk4Default',
				type : 'string'
			},
			{
				name : 'tk5Default',
				type : 'string'
			},
			{
				name : 'tk6Default',
				type : 'string'
			},
			{
				name : 'tk7Default',
				type : 'string'
			},
			{
				name : 'tk8Default',
				type : 'string'
			},
			{
				name : 'tk9Default',
				type : 'string'
			},
			{
				name : 'tk10Default',
				type : 'string'
			},
			{
				name : 'distantTk1Default',
				type : 'string'
			},
			{
				name : 'distantTk2Default',
				type : 'string'
			},
			{
				name : 'distantTk3Default',
				type : 'string'
			},
			{
				name : 'distantTk4Default',
				type : 'string'
			},
			{
				name : 'distantTk5Default',
				type : 'string'
			},
			{
				name : 'distantTk6Default',
				type : 'string'
			},
			{
				name : 'distantTk7Default',
				type : 'string'
			},
			{
				name : 'distantTk8Default',
				type : 'string'
			},
			{
				name : 'distantTk9Default',
				type : 'string'
			},
			{
				name : 'distantTk10Default',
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
			}
	]

});