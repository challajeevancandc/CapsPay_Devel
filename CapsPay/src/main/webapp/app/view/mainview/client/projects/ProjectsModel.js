/**
 * This class is the view model for the Projects view of client section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.projects.ProjectsModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-projects-viewmodel',
	requires : ['CapsPay.model.client.Projects'],
	stores : {
		projectsList : {
			model : 'CapsPay.model.client.Projects',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [{
				property : 'projectName',
				direction : 'ASC'
			}],
			proxy : {
				type : 'ajax',
				url : 'projectController/getProjectList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortOrder',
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
		// am Dept combo list from lookup by AM-DEPARTMENT
		amDepartmentList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'AM-DEPARTMENT'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Budget combo list from lookup by BUDGET
		budgetList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'BUDGET'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Budget combo list from lookup by PROJECT-SPECIAL-RULE
		specialRuleList : {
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
		// Budget combo list from lookup by PROJECT-CATEGORY
		projectCategoryList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'PROJECT-CATEGORY'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Hire Location combo list from Hire Location
		hireLocationList : {
			model : 'CapsPay.model.system.HireLocation',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'hireLocationController/getHireLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		trackingKeySetComboList : {
			model : 'CapsPay.model.system.TrackingKeySet',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'trackingKeySetController/getTrackingKeySetComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		defaultWorkZoneComboList : {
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

		costGroupComboList : {
			model : 'CapsPay.model.setup.CostGroup',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'costGroupController/getCostGroupComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		diskFormatComboList : {
			model : 'CapsPay.model.setup.DiskFormat',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'diskFormatController/getDiskFormatComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		clientBillingContactComboList : {
			model : 'CapsPay.model.client.ClientBillingContact',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientBillingContactController/getClientBillingContactComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		wcGroupComboList : {
			model : 'CapsPay.model.setup.WcGroup',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcGroupController/getWcGroupComboList',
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

		projectLocation1ComboList : {
			model : 'CapsPay.model.project.ProjectLocations',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getClientWorkLocationList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		projectLocation2ComboList : {
			model : 'CapsPay.model.project.ProjectLocations',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getClientWorkLocationList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		projectLocation3ComboList : {
			model : 'CapsPay.model.project.ProjectLocations',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getClientWorkLocationList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		projectLocation4ComboList : {
			model : 'CapsPay.model.project.ProjectLocations',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getClientWorkLocationList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		creditTermsList : {
			//fields : ['creditTerms', 'creditTermsDescription'],
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'CLIENT_PAYMENT_TERMS'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		/*
			fields : ['creditTerms', 'creditTermsDescription'],
			data : [{
				"creditTerms" : "COD ACH",
				"creditTermsDescription" : "COD ACH - CAPS INITIATES NEXT-DAY ACH PAYMENT"
			}, {
				"creditTerms" : "COD CK",
				"creditTermsDescription" : "COD CK - CLIENT SENDS PAPER CHECK"
			}, {
				"creditTerms" : "COD EFT",
				"creditTermsDescription" : "COD EFT-CLIENT INITIATE THE WIRE SAME DAY"
			}
			// ...
			]
		*/},
		//	For Product Line Combo List
		productLineComboList : {
			model : 'CapsPay.model.setup.ProductLine',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'productLineController/getProductLineComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// For Employee Citizen Status Combo List
		garnishmentWorkWeekComboList : {
			fields : ['garnishmentWorkWeek', 'garnishmentWorkWeekDesc'],
			data : [{
				"garnishmentWorkWeek" : "0",
				"garnishmentWorkWeekDesc" : "Sunday"
			}, {
				"garnishmentWorkWeek" : "1",
				"garnishmentWorkWeekDesc" : "Monday"
			}, {
				"garnishmentWorkWeek" : "2",
				"garnishmentWorkWeekDesc" : "Tuesday"
			}, {
				"garnishmentWorkWeek" : "3",
				"garnishmentWorkWeekDesc" : "Wednesday"
			}, {
				"garnishmentWorkWeek" : "4",
				"garnishmentWorkWeekDesc" : "Thursday"
			}, {
				"garnishmentWorkWeek" : "5",
				"garnishmentWorkWeekDesc" : "Friday"
			}, {
				"garnishmentWorkWeek" : "6",
				"garnishmentWorkWeekDesc" : "Saturday"
			}
			// ...
			]
		},
		payFrequencyList : {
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
		extrasProjectTypeList : {
			fields : ['extrasProjectTypeId', 'extrasProjectType'],
			data : [{
				"extrasProjectTypeId" : "1",
				"extrasProjectType" : "Commercial"
			}, {
				"extrasProjectTypeId" : "2",
				"extrasProjectType" : "Feature"
			}, {
				"extrasProjectTypeId" : "3",
				"extrasProjectType" : "OTT"
			}, {
				"extrasProjectTypeId" : "4",
				"extrasProjectType" : "Television"
			}, {
				"extrasProjectTypeId" : "5",
				"extrasProjectType" : "Promo"
			}, {
				"extrasProjectTypeId" : "6",
				"extrasProjectType" : "Other"
			}
			]
		},
		assessmentTypeList :{
		   fields : ['assessmentTypeId', 'assessmentTypeDesc'],
		   data : [{
				"assessmentTypeId" : "1",
				"assessmentTypeDesc" : "Timecard Creation"
			},{
				"assessmentTypeId" : "2",
				"assessmentTypeDesc" : "Timecard Review"
			}]	
		},
		projectPayPeriodList : {
			fields : ['payPeriodId', 'payPeriod'],
			data : [{
				"payPeriodId" : "W",
				"payPeriod" : "Weekly"
			}, {
				"payPeriodId" : "BW",
				"payPeriod" : "Biweekly"
			}, {
				"payPeriodId" : "SM",
				"payPeriod" : "Semi-monthly"
			}, {
				"payPeriodId" : "M",
				"payPeriod" : "Monthly"
			}
			]
		}
	},
});