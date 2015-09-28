/**
 * project - Batches model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.Batches', {
	extend : 'Ext.data.Model',
	idProperty : 'batchId',
	fields : [
			{
				name : 'batchId' ,// idbatch //BatchNum
				type : 'int'
			},
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'officeId',
				type : 'int'
			},
			{
				name : 'officeInvoiceId',
				type : 'int'
			},
			{
				name : 'locationId',
				type : 'int'
			},
			{
				name : 'projectLocationId',
				type : 'int'
			},
			{
				name : 'clientProdJobNumId',
				type : 'int'
			},
			{
				name : 'invoiceId' ,
				type : 'int'
			},
			{
				name : 'invoiceGroupId' ,
				type : 'int'
			},
			{
				name : 'signatoryNumber',
				type : 'string'
			},
			{
				name : 'signatoryAccount',
				type : 'string'
			},

			{
				name : 'batchType',
				type : 'string'
			},
			{
				name : 'batchDescription',
				type : 'string'
			},
			{
				name : 'batchStatus',
				type : 'string'
			},
			{
				name : 'preConsolStatus' ,
				type : 'string'
			},
			{
				name : 'payDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.payDate), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'dueDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.dueDate), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'workStartDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.workStartDate), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'useFrenchHours',
				type : 'int'
			},
			{
				name : 'allowWalkingMeals',
				type : 'int'
			},
			{
				name : 'waiveMp',
				type : 'int'
			},
			{
				name : 'ignorePremiumOt',
				type : 'int'
			},
			{
				name : 'payPremiumOt' ,
				type : 'int'
			},
			{
				name : 'travelAtOtPremRate',
				type : 'int'
			},
			{
				name : 'ignoreProducersWeek',
				type : 'int'
			},
			{
				name : 'amTransactionNum' ,
				type : 'string'
			},
			{
				name : 'frenchHoursDay1',
				type : 'date'
			},
			{
				name : 'frenchHoursDay2',
				type : 'date'
			},
			{
				name : 'frenchHoursDay3',
				type : 'date'
			},
			{
				name : 'frenchHoursDay4',
				type : 'date'
			},
			{
				name : 'frenchHoursDay5',
				type : 'date'
			},
			{
				name : 'frenchHoursDay6',
				type : 'date'
			},
			{
				name : 'frenchHoursDay7',
				type : 'date'
			},
			{
				name : 'projectSpecialRule',
				type : 'string'
			},
			{
				name : 'suppressRegPay',
				type : 'int'
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'defaultOnProd',
				type : 'int'
			},
			{
				name : 'processStatus' ,
				type : 'string'
			},
			{
				name : 'checkMemo',
				type : 'string'
			},
			{
				name : 'checkPayPeriodOverride',
				type : 'string'
			},
			{
				name : 'isInternalUse',
				type : 'int'
			},
			{
				name : 'isRxdFromClient' ,
				type : 'int'
			},
			{
				name : 'isEtcBatch',
				type : 'int'
			},
			{
				name : 'isReviewed',
				type : 'int'
			},
			{
				name : 'isCfwtExempt',
				type : 'int'
			},
			{
				name : 'createDatetime',
				type : 'date',
					convert : function(v, record) {
						return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
					}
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
			},
			{
				name : 'employeeName',
				type : 'string',
				persist : false,
				convert : function(v, record) {return record.get('firstName') + ', '+ record.get('lastName');
				}
			},

			{
				name : 'numCards',	//Timecards
				type : 'int'
			},
			{
				name:'notes',	//Notes
				type : 'string'
			},
			{
				name:'officeAbrev',	//Office
				type : 'string'
			},
			{
				name:'projName',	//Project 
				type : 'string'
			},
			{
				name:'checkNumbersAssigned',	//checkNumbersAssigned
				type : 'string'
			},
			{
				name:'checksPrinted',	//Check Printed
				type : 'string'
			},
			{
				name:'sentToAccounting' ,//Sent to Accounting
				type : 'string'	
			},
			{
				name:'isAdjustment',	//isAdjustment
				type : 'int'
			}]

});