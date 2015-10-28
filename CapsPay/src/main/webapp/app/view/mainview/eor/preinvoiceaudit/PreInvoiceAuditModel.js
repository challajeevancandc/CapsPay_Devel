/**
 * Main -> EOR - PreInvoice/audit detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.main-eor-preinvoiceaudit-viewmodel',
			requires : [ 'CapsPay.model.eor.PreInvoice',
					'CapsPay.model.setup.Office' ],
			stores : {
				preInvoiceGroupList : {
					model : 'CapsPay.model.eor.PreInvoice',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'preInvoiceAuditController/getPreInvoiceGroupList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				preInvoiceOfficeComboList : {
					model : 'CapsPay.model.setup.Office',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'officeController/getOfficeComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});