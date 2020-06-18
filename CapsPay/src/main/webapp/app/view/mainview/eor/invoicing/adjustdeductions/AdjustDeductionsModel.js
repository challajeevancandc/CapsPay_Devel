/**
 * Main -> EOR - Invoice detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.adjustdeductions.AdjustDeductionsModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.main-eor-invoice-adjustdeductions-viewmodel',
	requires : ['CapsPay.model.eor.EorTaxes', 'CapsPay.model.common.Notes', 'CapsPay.model.timecard.TimecardDeductionTax'],
	stores : {
		postTaxDeductionEmployeeComboList : {
			fields : [{
				name : 'eorEmployeeId',
				type : 'int'
			}, {
				name : 'employeeDescription',
				type : 'string'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'adjustDeductionsController/getAdjustEorEmployeeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		eorTaxList : {
			model : 'CapsPay.model.eor.EorTaxes',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'adjustTaxesController/getAdjustEorTaxList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		postTaxDeductionsList : {
			model : 'CapsPay.model.timecard.TimecardDeductionTax',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'adjustDeductionsController/getAdjustPostTaxDeductionList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		adujustDeductionTaxesNoteList : {
			model : 'CapsPay.model.common.Notes',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'noteController/getNoteList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});