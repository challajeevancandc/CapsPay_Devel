Ext.define('CapsPay.view.mainview.eor.invoicing.AdjustBillingModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.main-eor-invoice-adjustbilling-viewmodel',
			requires : [ 'CapsPay.model.eor.AdjustBilling'],
			stores : {
				billingList : {
					model : 'CapsPay.model.eor.AdjustBilling',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'adjustBillingController/getAdjustBillingList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				
				employeeList : {
					model : 'CapsPay.model.eor.AdjustBilling',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'adjustBillingController/getEorEmployeeListByInvoiceGroupId',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				
				calcByComboList : {
					fields : [ 'calculateBy', 'calculateByDescription' ],
					data : [ {
						"calculateBy" : "%",
						"calculateByDescription" : "Percent"
					},{
						"calculateBy" : "FLATC",
						"calculateByDescription" : "FLATC"
					}, {
						"calculateBy" : "FLATH",
						"calculateByDescription" : "FLATH"
					} ]
				}
			}

		});