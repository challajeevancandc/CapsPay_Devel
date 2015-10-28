Ext.define('CapsPay.model.project.ProjectEmployees', {
	extend : 'Ext.data.Model',
	fields : [
			/* Project Employees model for grid store */
			{
				name : 'id'
			},
			{
				name : 'idproject'
			},
			{
				name : 'idemployee'
			},
			{
				name : 'idcontract'
			},
			{
				name : 'idunioncontract'
			},
			{
				name : 'idschedule'
			},
			{
				name : 'idunionJurisdiction'
			},
			{
				name : 'wcompTypeCode'
			},
			{
				name : 'onProducerWeek'
			},
			{
				name : 'overtimeExempt'
			},
			{
				name : 'restrictTo8PerDay'
			},
			{
				name : 'allowPayBelowScale'
			},
			{
				name : 'accrualPaidUnworkedHol'
			},
			{
				name : 'amDept'
			},
			{
				name : 'cardNumber'
			},
			{
				name : 'isActive'
			},
			{
				name : 'zzEmail'
			},
			{
				name : 'payExpSepCheck'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},
			
			
			
			{
				name : 'idscheduleoccupation'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			},
			{
				name : 'payRate'
			},
			{
				name : 'distantPayRate'
			},
			{
				name : 'rateUnits'
			},
			{
				name : 'hourlyPayRate'
			},
			{
				name : 'distantHourlyPayRate'
			},
			{
				name : 'payPremiumOT'
			},
			{
				name : 'payPremiumOTBasedOn'
			},
			{
				name : 'distantPayPremiumOTBasedOn'
			},
			{
				name : 'hourlyOtRate'
			},
			{
				name : 'distantHourlyOtRate'
			},
			{
				name : 'minCallHrs'
			},
			{
				name : 'guaranteeHours'
			},
			{
				name : 'distantGuaranteeHours'
			},
			{
				name : 'guaranteeDays'
			},
			{
				name : 'distantGuaranteeDays'
			},
			{
				name : 'prodFee'
			},
			{
				name : 'distantProdFee'
			},
			{
				name : 'prodFeeCap'
			},
			{
				name : 'distantProdFeeCap'
			},
			{
				name : 'prodFeeUnits'
			},
			{
				name : 'tk1Default'
			},
			{
				name : 'tk2Default'
			},
			{
				name : 'tk3Default'
			},
			{
				name : 'tk4Default'
			},
			{
				name : 'tk5Default'
			},
			{
				name : 'tk6Default'
			},
			{
				name : 'tk7Default'
			},
			{
				name : 'tk8Default'
			},
			{
				name : 'tk9Default'
			},
			{
				name : 'tk10Default'
			},
			{
				name : 'distantTk1Default'
			},
			{
				name : 'distantTk2Default'
			},
			{
				name : 'distantTk3Default'
			},
			{
				name : 'distantTk4Default'
			},
			{
				name : 'distantTk5Default'
			},
			{
				name : 'distantTk6Default'
			},
			{
				name : 'distantTk7Default'
			},
			{
				name : 'distantTk8Default'
			},
			{
				name : 'distantTk9Default'
			},
			{
				name : 'distantTk10Default'
			}

	]

});