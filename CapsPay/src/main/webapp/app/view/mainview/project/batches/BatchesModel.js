/**
 * This class is the view model for the Batches view of project section in main app.
 *
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.BatchesModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.project-batches-viewmodel',
	requires : ['CapsPay.model.project.Batches', 'CapsPay.model.project.BatchDefault', 'CapsPay.model.setup.Office', 'CapsPay.model.project.BatchGrossDefaults','CapsPay.model.project.ProjectLocationCombo','CapsPay.model.project.ProjectLocations'],
	stores : {
		batchesList : {
			model : 'CapsPay.model.project.Batches',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchController/getBatchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		batchDefaultListStore : {
			model : 'CapsPay.model.project.BatchDefault',
			autoLoad : false,
			// autoSync: true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'batchController/getBatchDefaultList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		/*
		 * data : [{batchDefaultId : 0}], proxy: { type: 'memory' }
		 */
		},

		projectLocationComboList : {
			model : 'CapsPay.model.project.ProjectLocationCombo',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getProjectLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		workLocationComboList : {
			model : 'CapsPay.model.project.ProjectLocationCombo',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getProjectWorkLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		workZoneComboList : {
			model : 'CapsPay.model.system.WorkZone',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'workZoneController/getWorkZoneComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		officeComboList : {
			model : 'CapsPay.model.setup.Office',
			autoLoad : true,
			autoDestroy : true,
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

		officeComboListByVirtual : {
			model : 'CapsPay.model.setup.Office',
			autoLoad : true,
			autoDestroy : true,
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

		specialRuleComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'PROJECT-SPECIAL-RULE'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		clientProdJobNumberComboList : {
			model : 'CapsPay.model.client.ClientProdJobNumber',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientProdJobNumberController/getClientProdJobNumberComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		payrollSourceComboList : {
			fields : ['payrollSourceId', 'payrollSource', 'isActive'],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'batchController/getPayrollSourceComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		reportGroupComboList : {
			model : 'CapsPay.model.reports.ReportGroup',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'reportGroupController/getReportGroupComboWithDetailList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},



		shootDaysComboList : {
			fields : [{
				name : 'shootDays'
			}],
			autoLoad : true,
			data : [{
				shootDays : '0'
			}, {
				shootDays : '1'
			}, {
				shootDays : '2'
			}, {
				shootDays : '3'
			}, {
				shootDays : '4'
			}, {
				shootDays : '5'
			}, {
				shootDays : '6'
			}, {
				shootDays : '7'
			}, {
				shootDays : '8'
			}, {
				shootDays : '9'
			}, {
				shootDays : '10'
			}]

		},

		batchTypeList : {
			fields : ['batchType', 'batchTypeDesc'],
			data : [{
				"batchType" : "Crew",
				"batchTypeDesc" : "Crew"
			}, {
				"batchType" : "Actors",
				"batchTypeDesc" : "Actors"
			}, {
				"batchType" : "Extras",
				"batchTypeDesc" : "Extras"
			}, {
				"batchType" : "Accr-Payout",
				"batchTypeDesc" : "Accr-Payout"
			}, {
				"batchType" : "Adjustment",
				"batchTypeDesc" : "Adjustment"
			}, {
				"batchType" : "Reissue-Checks",
				"batchTypeDesc" : "Reissue-Checks"
			}, {
				"batchType" : "FeeOnly",
				"batchTypeDesc" : "FeeOnly"
			}, {
				"batchType" : "PensionOnly",
				"batchTypeDesc" : "PensionOnly"
			}
			// ...
			]
		},
		// for Batch Status Combo list
		batchStatusList : {
			fields : ['id', 'value'],
			data : [{
				"id" : "*",
				"value" : "* - Show batches in any status"
			}, {
				"id" : "Open",
				"value" : "Open - In process"
			}, {
				"id" : "Completed",
				"value" : "Input Complete - All timecards entered"
			}, {
				"id" : "Submitted",
				"value" : "Submitted to CAPS - Sent to CAPS by client"
			}, {
				"id" : "Approved",
				"value" : "Review Complete - Waiting to process checks"
			}, {
				"id" : "Sent",
				"value" : "Imported - Sent to process checks"
			}, {
				"id" : "Pre-Invoiced",
				"value" : "Pre-Invoiced - GTN run and fees calculated"
			}, {
				"id" : "Invoiced",
				"value" : "Invoiced - finalized but checks not printed"
			}, {
				"id" : "Invoiced-cp",
				"value" : "Invoiced-cp - Invoiced and checks printed"
			}, {
				"id" : "Sent to GL",
				"value" : "Sent to GL - Sent to Accounting / GL"
			}, {
				"id" : "InReview",
				"value" : "In Review"
			}, {
				"id" : "Submitted-ING",
				"value" : "Submitted - Ingestion"
			}, {
				"id" : "In Progress-ING",
				"value" : "In Progress - Ingestion"
			}, {
				"id" : "Completed-ING",
				"value" : "Completed - Ingestion"
			}, {
				"id" : "Error-ING",
				"value" : "Errored - Ingestion"
			}, {
				"id" : "Unclaimed",
				"value" : "Unclaimed"
			}
				// ...
			]
		},
		arrivalMethodComboList : {
			fields : ['arrivalMethodId', 'arrivalMethod', 'isActive'],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'batchController/getArrivalMethodComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		taxFrequencyComboList : {
			fields : ['type', 'value'],
			data : [{
				"payFrequencyId" : "D",
				"payFrequencyValue" : "Daily"
			}, {
				"payFrequencyId" : "W",
				"payFrequencyValue" : "Weekly"
			}, {
				"payFrequencyId" : "BW",
				"payFrequencyValue" : "Biweekly"
			}, {
				"payFrequencyId" : "SM",
				"payFrequencyValue" : "Semi-Monthly"
			}, {
				"payFrequencyId" : "M",
				"payFrequencyValue" : "Monthly"
			}, {
				"payFrequencyId" : "Q",
				"payFrequencyValue" : "Quarterly"
			}, {
				"payFrequencyId" : "SA",
				"payFrequencyValue" : "Semi-Annual"
			}, {
				"payFrequencyId" : "A",
				"payFrequencyValue" : "Annual"
			}]
		}
	}

});