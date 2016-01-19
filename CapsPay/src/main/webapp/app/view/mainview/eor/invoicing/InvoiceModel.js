/**
 * Main -> EOR - Invoice detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.InvoiceModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.main-eor-invoice-viewmodel',
			requires : [ 'CapsPay.model.eor.Invoice',
					'CapsPay.model.setup.Office' ],
			stores : {
				invoiceList : {
					model : 'CapsPay.model.eor.Invoice',
					autoLoad : false,
					autoDestroy : true,
					remoteSort : false,
					pageSize : 100,//Helper.getDefaultPageSize(),
					startIndex : 0,
					remoteFilter : false,
					/*sorters : [ {
						property : 'glAccount',
						direction : 'asc'
					} ],*/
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
					/*pageLimit : 100,//Helper.getDefaultPageSize(),
					pageOffset : 0,
					remoteFilter : false,
					sorters : [ {
						property : 'invoiceGroupId',
						direction : 'asc'
					} ],
					proxy : {
						type : 'ajax',
						url : 'invoiceController/getInvoiceList',
						rsimpleSortMode : false,
						startParam : 'pageOffset',
						limitParam : 'pageLimit',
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
					}*/
				},
				invoiceOfficeComboList : {
					model : 'CapsPay.model.eor.PreInvoice',
					autoLoad : true,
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
				statusList : {
					fields : [ 'status', 'statusName' ],
					data : [ {
						"status" : "Processed",
						"statusName" : "Processed"
					}, {
						"status" : "Errored",
						"statusName" : "Errored"
					},
					 {
						"status" : "Processed-cp",
						"statusName" : "Processed-cp"
					},
					{
						"status" : "Processed-cp(H)",
						"statusName" : "Processed-cp(H)"
					}
					]
				},
				batchTypesList : {
					fields : [ 'batchType', 'batchTypeName' ],
					data : [ {
						"batchType" : "Accr-Payout",
						"batchTypeName" : "Accr-Payout"
					}, 
					{
						"batchType" : "Actors",
						"batchTypeName" : "Actors"
					}, 
					{
						"batchType" : "Adjustment",
						"batchTypeName" : "Adjustment"
					},
					{
						"batchType" : "Crew",
						"batchTypeName" : "Crew"
					},
					{
						"batchType" : "Extras",
						"batchTypeName" : "Extras"
					},
					{
						"batchType" : "FeeOnly",
						"batchTypeName" : "FeeOnly"
					},
					{
						"batchType" : "Reissue-Checks",
						"batchTypeName" : "Reissue-Checks"
					}
					]
				},
				 checkPrinterList: { // concept of chained store
			            source  : '{reportPrinterList}',
			            filters: [{
			                property: 'checkPrinter',
			                value: '1',
			                operator: '='
			            }],
			            sorters: [{
			                property: 'printerName',
			                direction: 'ASC'
			            }]
			        },
			        checkSortOrderList :{
						fields:[{name : 'checkSortOrder'},{name :'description'}],
						autoLoad : false,
						data :[{ checkSortOrder :"LastFirst",        description :"Last, First"},
								{checkSortOrder :"BatchLastFirst",   description :"Batch, Last, First"},
								{checkSortOrder :"ProjectLastFirst", description :"Project, Last, First"},
								{checkSortOrder :"ClientLastFirst",  description :"Client, Last, First"},
								{checkSortOrder :"DDCheckLast",      description :"DD, Check, Last"},
								{checkSortOrder :"PaperlessCheck",   description :"Paperless Check"}
								
								]
					},
					bankAccountList :{
						//model :'CapsPay.model.eor.BankAccount',
						fields:[{name : 'idbank'},{name :'bankName'},{name :'city'},{name :'bankAccount'},{name :'bankNo'},{name :'display'}],
						autoLoad : false,
						proxy : {
							type : 'ajax',
							url : 'invoiceController/getBankAccountList',
							reader : {
								type : 'json',
								rootProperty : ''
							}
						}
					}
			}

		});