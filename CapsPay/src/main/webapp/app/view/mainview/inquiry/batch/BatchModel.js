/**
 * This class is the view model for the Batch view of inquiry section in main
 * app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.batch.BatchModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.inquiry-batch-viewmodel',
	requires : [ 'CapsPay.model.inquiry.Batch' ],
	stores : {
		batchInquiryList : {
			model : 'CapsPay.model.inquiry.Batch',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,//Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [ {
				property : 'batchId',
				direction : 'asc'
			} ],
			proxy : {
				type : 'ajax',
				url : 'batchInquiryController/getBatchInquiryList',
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
					rootProperty : 'dataList',
					totalProperty : 'dataTotals'
				}
			}
		},
				// for Batch Status Combo
		batchStatusComboList : {
			fields : [ 'batchStatus', 'batchStatusDescription' ],
			data : [ {
				"batchStatus" : "*",
				"batchStatusDescription" : "Any status"
			}, {
				"batchStatus" : "Open",
				"batchStatusDescription" : "Open - In process"
			}, {
				"batchStatus" : "Invoiced",
				"batchStatusDescription" : "Invoiced"
			}
			// ...
			]
		},
		OfficeComboList : {
			model : 'CapsPay.model.inquiry.Batch',
			autoLoad : false,
			proxy : {
				extraParams:{
					isVirtualOffice : 0
				},
				type : 'ajax',
				url : 'officeController/getOfficeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		clientComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientController/clientHeaderComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		projectComboList:{
			model:'CapsPay.model.client.Projects',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'projectController/getProjectHeaderComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});