Ext.define('CapsPay.model.eor.AdjustBilling', {
	extend : 'Ext.data.Model',
	idProperty : 'timecardBillingId',
	fields : [
			{
				name : 'lastName',
				type  : 'string'
			},
			{
				name : 'firstName',
				type  : 'string'
			},
			{
				name : 'ssn',
				type  : 'string'
			},
			{
				name : 'scheduleOccupation', // Job title
				type  : 'string'
			},
			/*{
				name : 'billingType',
				type  : 'string'
			},*/
			{
				name : 'taxRate',
				type  : 'float'
			},
			{
				name : 'calculateBy',
				type  : 'string'
			},
			{
				name : 'amountBilledOn',
				type  : 'float'
			},
			{
				name : 'taxableAmount',
				type  : 'float'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type  : 'int'
			}, {
				name : 'updateUser',
				type  : 'int'
			},
			{
				name : 'userId',
				type  : 'string'
			},
			{
				name : 'lineType',
				type  : 'string'
			},
			{
				name : 'taxType',
				type  : 'string'
			},
			{
				name : 'deductionType',
				type  : 'string'
			},
			{
				name : 'fringeType',
				type  : 'string'
			},
			{
				name : 'isFlat',
				type  : 'int'
			},{
				name : 'calculateBy',
				type  : 'string'
			},{
				name : 'taxableAmount',
				type  : 'float'
			},{
				name : 'wcCode',
				type  : 'string'
			},{
				name : 'workDate',
				type  : 'string'
			},{
				name : 'clientProductionJobNumberId',
				type  : 'int'
			},{
				name : 'country',
				type  : 'string'
			},{
				name : 'workState',
				type  : 'string'
			},{
				name : 'lineType',
				type  : 'string'
			}]
});