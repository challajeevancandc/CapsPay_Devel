/**
 * Client - clients viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.client.clients.ClientsModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.client.Clients', 'CapsPay.model.system.LookUpTable', 'CapsPay.model.system.TrackingKeySet', 'CapsPay.model.reports.ReportGroup', 'CapsPay.model.setup.DiskFormat', 'CapsPay.model.setup.CostGroup', 'CapsPay.model.setup.WcGroup', 'CapsPay.model.setup.ClientBillingPool',
			'CapsPay.model.setup.ProductLine', 'CapsPay.model.client.ParentClient', 'CapsPay.model.client.ClientProdCoHierarchy'],
	alias : 'viewmodel.client-clients-viewmodel',
	stores : {
		/* Clients store declaration */
		clientList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [{
				property : 'clientName',
				direction : 'asc'
			}],
			proxy : {
				type : 'ajax',
				url : 'clientsController/getClientsList',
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
		ccProdNumberList : {
			model : 'CapsPay.model.client.ClientProdCoHierarchy',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getProdCoNumbers',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// client Type combo list from lookup by CLIENT-TYPE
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
		defaultDepartmentComboList : {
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
		reportGroupComboList : {
			model : 'CapsPay.model.reports.ReportGroup',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'reportGroupController/getReportGroupComboWithDetailList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		diskFormatComboList : {
			model : 'CapsPay.model.setup.DiskFormat',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'diskFormatController/getDiskFormatComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Cost group combo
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
		clientParentComboList : {
			model : 'CapsPay.model.client.ParentClient',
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
		projectSpecialRuleComboList : {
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
		timecardSOWComboList : {
			fields : ['timeCardSow', 'timecardSOWDescription'],
			data : [{
				"timeCardSow" : "ANY",
				"timecardSOWDescription" : "ANY - Allow any day as Start Of Week"
			}, {
				"timeCardSow" : "SUNPRIOR",
				"timecardSOWDescription" : "SUNPRIOR - Allow any day, but use prior Sunday as Start of Week"
			}, {
				"timeCardSow" : "SUNONLY",
				"timecardSOWDescription" : "SUNONLY - Only allow Sundays as Start Of Week"
			}, {
				"timeCardSow" : "MONONLY",
				"timecardSOWDescription" : "MONONLY - Only allow Mondays as Start Of Week"
			}
			// ...
			]
		},
		producersWeekSOWComboList : {
			fields : ['producersWeekSow', 'producersWeekSOWDesc'],
			data : [{
				"producersWeekSow" : " ",
				"producersWeekSOWDesc" : " "
			}, {
				"producersWeekSow" : "ANY",
				"producersWeekSOWDesc" : "ANY - Allow any day as Start Of Producer's Week"
			}, {
				"producersWeekSow" : "SUNONLY",
				"producersWeekSOWDesc" : "SUNONLY - Only allow Sundays as Start Of Producer's Week"
			}, {
				"producersWeekSow" : "MONONLY",
				"producersWeekSOWDesc" : "MONONLY - Only allow Mondays as Start Of Producer's Week"
			}
			// ...
			]
		},
		premiumOTComboList : {
			fields : ['premiumOT', 'premiumOTDesc'],
			data : [{
				"premiumOT" : "1",
				"premiumOTDesc" : "No Premium OT allowed"
			}, {
				"premiumOT" : "0",
				"premiumOTDesc" : "Original Premium OT allowed"
			}, {
				"premiumOT" : "2",
				"premiumOTDesc" : "New Premium OT via multipliers allowed"
			}
			// ...
			]
		},
		clientBillingPoolComboList : {
			model : 'CapsPay.model.setup.ClientBillingPool',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientBillingPoolController/getClientBillingPoolComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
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
		wcGroupComboList : {
			model : 'CapsPay.model.setup.WcGroup',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'wcGroupController/getWcGroupComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		checkSubDetailComboList : {
			fields : ['checkStubId', 'checkStubType'],
			data : [{
				"checkStubId" : "none",
				"checkStubType" : "None"
			}, {
				"checkStubId" : "weeklycc",
				"checkStubType" : "Weekly with CC"
			}, {
				"checkStubId" : "dailywo",
				"checkStubType" : "Daily no CC"
			}, {
				"checkStubId" : "dailycc",
				"checkStubType" : "Daily with CC"
			}, {
				"checkStubId" : "feature",
				"checkStubType" : "Feature"
			}, {
				"checkStubId" : "dailycpjn",
				"checkStubType" : "Daily with CPJN"
			}
			// ...
			]
		},
		creditTermsComboList : {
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
		},
		trainingTrustLimitMetList : {
			fields : ['trainingTrustLimitMet'],
			data : [{
				"trainingTrustLimitMet" : "2020"
			}, {
				"trainingTrustLimitMet" : "2021"
			}, {
				"trainingTrustLimitMet" : "2022"
			}, {
				"trainingTrustLimitMet" : "2023"
			}, {
				"trainingTrustLimitMet" : "2024"
			}, {
				"trainingTrustLimitMet" : "2025"
			}, {
				"trainingTrustLimitMet" : "2026"
			}, {
				"trainingTrustLimitMet" : "2027"
			}, {
				"trainingTrustLimitMet" : "2028"
			}, {
				"trainingTrustLimitMet" : "2029"
			}, {
				"trainingTrustLimitMet" : "2030"
			}, {
				"trainingTrustLimitMet" : "2031"
			}, {
				"trainingTrustLimitMet" : "2032"
			}, {
				"trainingTrustLimitMet" : "2033"
			}, {
				"trainingTrustLimitMet" : "2034"
			}, {
				"trainingTrustLimitMet" : "2035"
			}, {
				"trainingTrustLimitMet" : "2036"
			}, {
				"trainingTrustLimitMet" : "2037"
			}, {
				"trainingTrustLimitMet" : "2038"
			}, {
				"trainingTrustLimitMet" : "2039"
			}, {
				"trainingTrustLimitMet" : "2040"
			}, {
				"trainingTrustLimitMet" : "2041"
			}, {
				"trainingTrustLimitMet" : "2042"
			}, {
				"trainingTrustLimitMet" : "2043"
			}, {
				"trainingTrustLimitMet" : "2044"
			}, {
				"trainingTrustLimitMet" : "2045"
			}, {
				"trainingTrustLimitMet" : "2046"
			}, {
				"trainingTrustLimitMet" : "2047"
			}, {
				"trainingTrustLimitMet" : "2048"
			}, {
				"trainingTrustLimitMet" : "2049"
			}, {
				"trainingTrustLimitMet" : "2050"
			}]
		},
		payPeriodSOWList : {
			fields : ['payPeriodSOWId', 'payPeriodSOW'],
			data : [{
				"payPeriodSOWId" : "0",
				"payPeriodSOW" : "Sunday"
			}, {
				"payPeriodSOWId" : "1",
				"payPeriodSOW" : "Monday"
			}, {
				"payPeriodSOWId" : "2",
				"payPeriodSOW" : "Tuesday"
			}, {
				"payPeriodSOWId" : "3",
				"payPeriodSOW" : "Wednesday"
			}, {
				"payPeriodSOWId" : "4",
				"payPeriodSOW" : "Thursday"
			}, {
				"payPeriodSOWId" : "5",
				"payPeriodSOW" : "Friday"
			}, {
				"payPeriodSOWId" : "6",
				"payPeriodSOW" : "Saturday"
			}
			// ...
			]
		},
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
	}
});