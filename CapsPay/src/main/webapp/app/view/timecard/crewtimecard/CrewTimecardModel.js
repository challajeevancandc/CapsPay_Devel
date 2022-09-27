/**
 * Crew Timecard viewModel
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.crewtimecard.CrewTimecardModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.timecard.TimecardDay', 'CapsPay.model.system.Location', 'CapsPay.model.setup.Union', 'CapsPay.model.system.WorkZone', 'CapsPay.model.system.WorkStatus', 'CapsPay.model.client.ClientProdJobNumber', 'CapsPay.model.system.HireLocation',
			'CapsPay.model.timecard.TimecardOccupation', 'CapsPay.model.eor.EorEmployeeExternal','CapsPay.model.eor.Agent'],
            //'CapsPay.model.setup.Contracts', 
            //'CapsPay.model.setup.ContractUnionScheduleOccupation',
            //'CapsPay.model.setup.ContractUnionSchedule',
	alias : 'viewmodel.crewtimecard-viewmodel',
	stores : {
		/* Crew Timecard store declaration */
		timecardDayList : {
			model : 'CapsPay.model.timecard.TimecardDay',
			autoLoad : false,
			proxy : {
				type : 'memory',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		eorEmpolyeeExternalSearchList : {
			model : 'CapsPay.model.eor.EorEmployeeExternal',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeExternalSearch',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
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

		workLocationComboList : {
			fields : ['projectLocationId', 'locationId', 'locationCode'],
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
			model : 'CapsPay.model.timecard.TimecardOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationController/getOccupationComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		timecardDayJobTitleComboList : {
			model : 'CapsPay.model.timecard.TimecardOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationController/getOccupationComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		/*
		 * TimecardOccupationComboList : { model : 'CapsPay.model.timecard.TimecardOccupation', autoLoad : false, proxy : { type : 'ajax', url : 'crewTimecardController/getProjectEmployeeOccupationComboListForTimecard', reader : { type : 'json', rootProperty : '' } } },
		 */

		unionLocalComboList : {
			model : 'CapsPay.model.setup.Union',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'unionController/getUnionLocalComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		taxFrequencyComboList : {
			fields : ['type', 'value'],
			data : [{
				'type' : 'W',
				'value' : 'Weekly'
			}, {
				'type' : 'BW',
				'value' : 'Bi-Weekly'
			}, {
				'type' : 'SM',
				'value' : 'Semi-Mthly'
			}, {
				'type' : 'M',
				'value' : 'Monthly'
			}]
		},

		rateUnitComboList : {
			fields : ['rateUnit', 'description'],
			data : [{
				'rateUnit' : 'H',
				'description' : 'Hour'
			}, {
				'rateUnit' : 'D',
				'description' : 'Day'
			}, {
				'rateUnit' : 'W',
				'description' : 'Week'
			}]
		},

		sickOrVacationComboList : {
			fields : ['sickOrVacation', 'description'],
			data : [{
				'sickOrVacation' : '',
				'description' : ''
			}, {
				'sickOrVacation' : 'S',
				'description' : 'Sick'
			}, {
				'sickOrVacation' : 'V',
				'description' : 'Vacation'
			}, {
				'sickOrVacation' : 'B',
				'description' : 'Bereavement'
			}]
		},

		hireLocationComboList : {
			model : 'CapsPay.model.system.HireLocation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'hireLocationController/getHireLocationComboListForTimecard',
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