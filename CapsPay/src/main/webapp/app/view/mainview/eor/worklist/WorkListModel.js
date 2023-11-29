/**
 * This class is the view model for the WorkList view of eor section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.worklist.WorkListModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-worklist-viewmodel',
	requires : ['CapsPay.model.eor.WorkList'],
	stores : {		
		workListDetails : {
			model : 'CapsPay.model.eor.WorkList',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'workListController/getWorkListDetails',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : 'dataList',
					totalProperty : 'total'
				}
			}
		},
		
		officeComboList : {
			model : 'CapsPay.model.setup.Office',
			autoLoad : false,
			proxy : {
				extraParams : {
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
		
		projectComboList : {
			model : 'CapsPay.model.client.Projects',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workListController/getProjectComboListByClientId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		batchComboList : {
			model : 'CapsPay.model.project.BatchCombo',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchController/getWorkListBatchComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		coordinatorComboList : {
			model : 'CapsPay.model.client.ClientCoordinator',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientCoordinatorController/getClientCoordinatorComboWorkList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		clientTypeComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'CLIENT-TYPE'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		projectTypeList : {
			fields : [{
				name : 'contractType',
				type : 'string'
			}, {
				name : 'contractTypeId',
				type : 'int'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'contractController/getContractTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		batchStatusList : {
			fields : ['statusId', 'statusValue'],
			data : [{
				"statusId" : "All",
				"statusValue" : "Select All"
			}, {
				"statusId" : "Open",
				"statusValue" : "Open - In process"
			}, {
				"statusId" : "Completed",
				"statusValue" : "Input Complete - All timecards entered"
			}, {
				"statusId" : "Submitted",
				"statusValue" : "Submitted to CAPS - Sent to CAPS by client "
			}, {
				"statusId" : "SubmittedETC",
				"statusValue" : "Submitted/ETC"
			}, {
				"statusId" : "Approved",
				"statusValue" : "Review Complete"
			}, {
				"statusId" : "Sent",
				"statusValue" : "Imported - Sent to process checks"
			}, {
				"statusId" : "Pre-Invoiced",
				"statusValue" : "Pre-Invoiced - GTN run and fees calculated"
			}, {
				"statusId" : "Invoiced",
				"statusValue" : "Invoiced - finalized but checks not printed"
			}, {
				"statusId" : "Invoiced-cp",
				"statusValue" : "Invoiced-cp - Invoiced and checks printed"
			}, {
				"statusId" : "InReview",
				"statusValue" : "In Review"
			}, {
				"statusId" : "Sent to GL",
				"statusValue" : "Sent to GL"
			}, {
				"statusId" : "Unclaimed",
				"statusValue" : "Unclaimed"
			}]
		},
		
		batchesLastUpdatedByList : {
			fields : [{
				name : 'userId',
				type : 'string'
			}, {
				name : 'updateUser',
				type : 'int'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'batchController/getBatchesLastUpdatedByComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		clientParentComboList : {
			fields : [{
				name : 'clientId',
				type : 'int'
			}, {
				name : 'clientName',
				type : 'string'
			}, {
				name : 'amCustomerNum',
				type : 'string'
			}, {
				name : 'clientCustomerName',
				type : 'string',
				convert: function(v, record) {
	       			return record.get('clientName') + ' - ' + record.get('amCustomerNum')
	    		}
			}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientsController/getClientParentList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});