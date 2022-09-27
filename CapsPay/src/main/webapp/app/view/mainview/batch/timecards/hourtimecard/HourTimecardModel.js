/**
 * Hour Timecard viewModel
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardModel', {
	extend : 'Ext.app.ViewModel',
	requires : [
        'CapsPay.model.timecard.HourTimecardGross', 
        'CapsPay.model.system.Location', 
        'CapsPay.model.setup.Contracts', 
        'CapsPay.model.setup.ContractUnionScheduleOccupation', 
        'CapsPay.model.setup.ContractUnion', 
        'CapsPay.model.setup.ContractUnionSchedule', 
        'CapsPay.model.system.WorkZone',
		'CapsPay.model.system.WorkStatus', 
		'CapsPay.model.client.ClientProdJobNumber', 
		'CapsPay.model.project.ProjectLocationCombo',
		'CapsPay.model.eor.Agent'
	],
	alias : 'viewmodel.batch-hourtimecard-viewmodel',
	stores : {
		/* Hour Timecard store declaration */
		hourTimecardList : {
			model : 'CapsPay.model.timecard.HourTimecardGross',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'hourTimecardController/getHourTimecardList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		/*
		 * hourTimecardList : { model : 'CapsPay.model.timecard.HourTimecardGross', data : [{'workStartDate' : 'Fri 11/27/2015','workEndDate' : 'Fri 11/27/2015','workLocation': 'OR', 'unionLocal' : 'NON','jobTitle' : 'TOUR MANAGER','payType':'6-BONUS','productionJobNumber' : '','scale' :
		 * '1.0000','calculateRate' : '1000.0000','payUnits' : '1.0000','payAmount' : '1000.00','pensionHours' : '1.00'}] },
		 */

		// for Employee Search Combo
		eorEmployeeSearchComboList : {
			fields : ['searchType', 'searchBy'],
			data : [{
				"searchType" : "SSN",
				"searchBy" : "SSN#"
			}, {
				"searchType" : "AlternateEmployeeID",
				"searchBy" : "ETC Employee ID"
			}, {
				"searchType" : "SSN4LastName",
				"searchBy" : "Last 4 of SSN# + Last Name"
			}, {
				"searchType" : "Names",
				"searchBy" : "Last Name, First Name"
			}, {
				"searchType" : "Phone",
				"searchBy" : "Phone"
			}, {
				"searchType" : "Corp",
				"searchBy" : "Corporation name"
			}, {
				"searchType" : "CorpFedId",
				"searchBy" : "Corporation Federal ID"
			}, {
				"searchType" : "ClientEmployeeID",
				"searchBy" : "Client Employee ID (Alt ID, Client ID)"
			}]
		},

		/*
		 * eorEmpolyeeSearchList1 : { model : 'CapsPay.model.eor.EorEmployee', autoLoad : true, autoDestroy : true, remoteSort : true, pageSize : 100,//Helper.getDefaultPageSize(), startIndex : 0, remoteFilter : true, sorters : [ { property : "lastName", direction : "asc" } ], proxy : { type :
		 * 'ajax', extraParams : { 'eorId' : 1, 'ssn' : "111111111", 'searchType':'', 'lastName':'', 'clientEmployeeId': 0, 'phone':'', 'corporation':'', 'corporationFedId':'', 'firstName' : '' }, url : 'eorEmployeeController/getEorEmpolyeeSearchList', simpleSortMode : true, startParam :
		 * 'startIndex', limitParam : 'pageSize', sortParam : 'sortColumn', directionParam : 'sortDirection', reader : { type : 'json', rootProperty : '' } } },
		 */
		workLocationComboList : {
			//fields : ['projectLocationId', 'locationId', 'locationCode'],
			model: 'CapsPay.model.project.ProjectLocationCombo',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				extraParams : {
					isExternalUser : 0
				},
				url : 'projectLocationController/getProjectWorkLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		contractComboList : {
			model : 'CapsPay.model.setup.Contracts',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractController/getContractComboListForHourcard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		agentAddress : {
			model : 'CapsPay.model.eor.Agent',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'agentController/getAgentAddress',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		jobTitleComboList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationController/getContractUnionScheduleOccupationComboListByScheduleId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		unionLocalComboList : {
			model : 'CapsPay.model.setup.ContractUnion',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionController/getContractUnionComboListByContractId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		scheduleComboList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleController/getContractUnionScheduleComboListByUnionId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		clientProductionJobNumberComboList : {
			model : 'CapsPay.model.client.ClientProdJobNumber',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientProdJobNumberController/getClientProdJobNumberComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		workZoneComboList : {
			model : 'CapsPay.model.system.WorkZone',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workZoneController/getWorkZoneComboListByUnionId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		workStatusComboList : {
			model : 'CapsPay.model.system.WorkStatus',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workStatusController/getWorkStatusComboListByUnionId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		taxFrequencyComboList : {
			fields : ['payFrequencyId', 'payFrequencyValue'],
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
			}
			]
		},
		
			// For Eor Employee Customer Num search
		eorEmployeeCustomerNum : {
			fields : [{
				name : 'clientId',
				type : 'int'
			}, {
				name : 'amCustomerNum',
				type : 'string'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeCustomerNum',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});