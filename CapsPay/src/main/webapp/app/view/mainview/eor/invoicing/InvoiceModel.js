/**
 * Main -> EOR - Invoice detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.InvoiceModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.main-eor-invoice-viewmodel',
	requires : ['CapsPay.model.eor.Invoice', 'CapsPay.model.setup.Office', 'CapsPay.model.eor.BankAccount'],
	stores : {
		invoiceList : {
			model : 'CapsPay.model.eor.Invoice',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : false,
			pageSize : 200,
			startIndex : 0,
			remoteFilter : false,
			storeId : 'invoiceListStoreId',
			proxy : {
				type : 'ajax',
				url : 'invoiceController/getInvoiceList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortDirection',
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
		invoiceOfficeComboList : {
			model : 'CapsPay.model.eor.PreInvoice',
			autoLoad : true,
			proxy : {
				extraParams : {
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
		statusList : {
			fields : ['status', 'statusName'],
			data : [{
				"status" : "Processed",
				"statusName" : "Processed"
			}, {
				"status" : "READY TO PRINT",
				"statusName" : "READY TO PRINT"
			}, {
				"status" : "Errored",
				"statusName" : "Errored"
			}, {
				"status" : "Processed-cp",
				"statusName" : "Processed-cp"
			}, {
				"status" : "Processed-cp(H)",
				"statusName" : "Processed-cp(H)"
			}]
		},
		approvalStatusComboList : {
			fields : ['approvalStatus', 'approvalStatusDescpription'],
			data : [{
				"approvalStatus" : 1,
				"approvalStatusDescpription" : "Client Approved"
			}, {
				"approvalStatus" : 2,
				"approvalStatusDescpription" : "No Approval Required"
			}]
		},
		batchTypesList : {
			fields : ['batchType', 'batchTypeName'],
			data : [{
				"batchType" : "Accr-Payout",
				"batchTypeName" : "Accr-Payout"
			}, {
				"batchType" : "Actors",
				"batchTypeName" : "Actors"
			}, {
				"batchType" : "Adjustment",
				"batchTypeName" : "Adjustment"
			}, {
				"batchType" : "Crew",
				"batchTypeName" : "Crew"
			}, {
				"batchType" : "Extras",
				"batchTypeName" : "Extras"
			}, {
				"batchType" : "FeeOnly",
				"batchTypeName" : "FeeOnly"
			}, {
				"batchType" : "Reissue-Checks",
				"batchTypeName" : "Reissue-Checks"
			}, {
				"batchType" : "PensionOnly",
				"batchTypeName" : "PensionOnly"
			}]
		},
		checkPrinterList : {
			model : 'CapsPay.model.system.SystemPrinter',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'systemPrinterController/getCheckPrinterList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},saveApproved : {
			model : 'CapsPay.model.system.SystemPrinter',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'invoiceController/saveApproved',
				actionMethods: { create: 'POST', read: 'POST', update: 'POST', destroy: 'POST' },
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		reportPrinterList : {
			model : 'CapsPay.model.system.SystemPrinter',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'systemPrinterController/getCheckPrinterList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		checkSortOrderList : {
			fields : [{
				name : 'checkSortOrder'
			}, {
				name : 'description'
			}],
			autoLoad : false,
			data : [{
				checkSortOrder : "LastFirst",
				description : "Last, First"
			}, {
				checkSortOrder : "BatchLastFirst",
				description : "Batch, Last, First"
			}, {
				checkSortOrder : "ProjectLastFirst",
				description : "Project, Last, First"
			}, {
				checkSortOrder : "ClientLastFirst",
				description : "Client, Last, First"
			}, {
				checkSortOrder : "DDCheckLast",
				description : "DD, Check, Last"
			}, {
				checkSortOrder : "PaperlessCheck",
				description : "Paperless Check"
			}

			]
		},
		bankAccountList : {
			model : 'CapsPay.model.eor.BankAccount',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'bankAccountController/getBankAccountComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});