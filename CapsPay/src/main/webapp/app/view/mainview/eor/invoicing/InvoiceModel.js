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
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'invoiceController/getInvoiceList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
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
				reportPrinterList :{
					//model : 'CapsPay.model.setup.Office',
					fields:[{name : 'idPrinter'},{name :'printerName'},{name :'reportPrinter'},{name :'checkPrinter'}],
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'invoiceController/getPrintersByOfficeAndType',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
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