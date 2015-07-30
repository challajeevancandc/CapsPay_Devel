/**
 * project - Batches model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.Batches', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id' // idbatch //BatchNum
			},
			{
				name : 'idproject'
			},
			{
				name : 'idoffice'
			},
			{
				name : 'idofficeInvoice'
			},
			{
				name : 'idlocation'
			},
			{
				name : 'idProjectLocation'
			},
			{
				name : 'idclientProdJobNum'
			},
			{
				name : 'idInvoice' //
			},
			{
				name : 'idInvoicegroup' //
			},
			{
				name : 'signatoryNumber'
			},
			{
				name : 'signatoryAccount'
			},

			{
				name : 'batchType'
			},
			{
				name : 'batchDescription'
			},
			{
				name : 'batchStatus'
			},
			{
				name : 'preConsolStatus' //
			},
			{
				name : 'payDate'
			},
			{
				name : 'dueDate'
			},
			{
				name : 'workStartDate'
			},
			{
				name : 'useFrenchHours'
			},
			{
				name : 'allowWalkingMeals'
			},
			{
				name : 'waiveMp'
			},
			{
				name : 'ignorePremiumOt'
			},
			{
				name : 'payPremiumOt' // ALLOW_PREMIUM_OT
			},
			{
				name : 'travelAtOtPremRate'
			},
			{
				name : 'ignoreProducersWeek'
			},
			{
				name : 'amTransactionNum' //
			},
			{
				name : 'frenchHoursDay1'
			},
			{
				name : 'frenchHoursDay2'
			},
			{
				name : 'frenchHoursDay3'
			},
			{
				name : 'frenchHoursDay4'
			},
			{
				name : 'frenchHoursDay5'
			},
			{
				name : 'frenchHoursDay6'
			},
			{
				name : 'frenchHoursDay7'
			},
			{
				name : 'projectSpecialRule'
			},
			{
				name : 'suppressRegPay'
			},
			{
				name : 'workZone'
			},
			{
				name : 'defaultOnProd'
			},
			{
				name : 'processStatus' //
			},
			{
				name : 'checkMemo'
			},
			{
				name : 'checkPayPeriodOverride'
			},
			{
				name : 'isInternalUse'
			},
			{
				name : 'isRxdFromClient' //
			},
			{
				name : 'isEtcBatch'
			},
			{
				name : 'isReviewed'
			},
			{
				name : 'isCfwtExempt'
			},
			{
				name : 'createDatetime'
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
				name : 'employeeName',
				type : 'string',
				convert : function(v, record) {
					return record.get('firstName') + ', '
							+ record.get('lastName');
				}
			},

			{
				name : 'numCards'	//Timecards
			},
			{
				name:'notes'	//Notes
			},
			{
				name:'officeAbrev'	//Office
			},
			{
				name:'projName'	//Project 
			},
			{
				name:'checkNumbersAssigned'	//checkNumbersAssigned
			},
			{
				name:'checksPrinted'	//Check Printed
			},
			{
				name:'sentToAccounting' //Sent to Accounting
			},
			{
				name:'isAdjustment'	//isAdjustment
			}]

});