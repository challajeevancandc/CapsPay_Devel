/**
 * Client - clients viewmodel
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.client.clients.ClientsModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.client.Clients' ],
	alias : 'viewmodel.client-clients-viewmodel',
	stores : {
		/*Clients store declaration*/
		clientList : {
			 model : 'CapsPay.model.client.Clients',
			 autoLoad : false,
			 autoDestroy : true,
			 remoteSort:true,
			 pageSize: 200,//Helper.getDefaultPageSize(),
			 startIndex: 0,
			 remoteFilter:true,
			 sorters:[{
				 property:'clientName',
				 direction:'asc'
			 }],
			proxy : {
				type : 'ajax',
				url : 'clientsController/getClientsList',
				extraParams : {
					eorId : 1//Helper.getEorId()
				},
				simpleSortMode: true,
	            startParam: 'startIndex',
	            limitParam: 'pageSize',
	            sortParam: 'sortColumn',
	            directionParam: 'sortOrder',
	            actionMethods: {
	                read: 'GET'
	            },
				reader : {
					type : 'json',
					rootProperty : ''
					//rootProperty: 'data',
		            //totalProperty: 'total'
				}
			}
		},
		clietTypeComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getClietTypeComboList',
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
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getDefaultDepartmentComboList',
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
				url : 'reportGroupController/getReportGroupComboList',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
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
					rootProperty : 'Clients'
				}
			}
		},
		costGroupComboList : {
			model : 'CapsPay.model.setup.CostGroup',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'costGroupController/getCostGroupComboList',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		clientParentComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getClientParentComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		defaultProjectSpecialRuleComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getDefaultProjectSpecialRuleComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		timecardSOWComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getTimecardSOWComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		producersWeekSOWComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getProducersWeekSOWComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		premiumOTComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getPremiumOTComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		billingPoolComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getBillingPoolComboList',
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
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getCheckSubDetailComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		creditTermsComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getCreditTermsComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}
});