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
					autoDestroy : true,
					remoteSort : false,
					pageLimit : 100,//Helper.getDefaultPageSize(),
					pageOffset : 0,
					remoteFilter : false,
					/*sorters : [ {
						property : 'glAccount',
						direction : 'asc'
					} ],*/
					proxy : {
						type : 'ajax',
						url : 'preInvoiceAuditController/getPreInvoiceAuditList',
						simpleSortMode : false,
						startParam : 'pageOffset',
						limitParam : 'pageLimit',
						actionMethods : {
							read : 'GET'
						},
						jsonData : true,
						reader : {
							type : 'json',
							rootProperty : 'data',
							totalProperty : 'total'
						}
					}
				},
				preInvoiceOfficeComboList : {
					model : 'CapsPay.model.eor.PreInvoice',
					autoLoad : false,
					proxy : {
						extraParams:{
							isVirtualOffice : 1
						},
						type : 'ajax',
						url : 'officeController/getOfficeComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				timecardNoteList : {
					model : 'CapsPay.model.batch.Note',
					autoDestroy : true,
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'preInvoiceAuditController/getInvoiceNotes',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});