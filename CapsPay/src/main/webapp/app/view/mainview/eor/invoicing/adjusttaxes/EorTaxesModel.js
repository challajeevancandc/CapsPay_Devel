/**
 * Main -> EOR - Invoice detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.adjusttaxes.EorTaxesModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.main-eor-invoice-adjusttaxes-eortaxes-viewmodel',
	requires : ['CapsPay.model.eor.EorTaxes', 'CapsPay.model.common.Notes'],
	stores : {
		eorTaxEmployeeComboList : {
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
				url : 'adjustTaxesController/getAdjustEorEmployeeList',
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

		adujustTaxesNoteList : {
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