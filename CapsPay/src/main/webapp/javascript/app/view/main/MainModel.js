/**
 * This class is the view model for the Main view of the application.
 */
Ext.define('CapsPay.view.main.MainModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.NavigationMenuList','CapsPay.model.common.Country','CapsPay.model.common.State'],
    alias: 'viewmodel.main',
    data: {
        name: 'CapsPay'
    },
	stores:{
		NavigationMenuList:{
			  type: 'tree',
		      model: 'CapsPay.model.NavigationMenuList',
		      autoLoad: true,
		      rootVisible: false,
		      defaultRootProperty :'children',
		      //defaultRootText:'Admin App',
		      root: {
		        text: 'CapsPay'
		      }
		},
		
		themesList:{		      
		         model:'CapsPay.model.ComboModel',
				 autoLoad: true,
				 proxy: {
			            type: 'ajax',
			            url:CapsPay.util.Helper.getServicePath()+'ThemeList.json',
			            reader: {
			                type: 'json',
			                rootProperty: 'Themes'
			            }
			        }
		},
		//For Country combo list
		countryList:{
			 model:'CapsPay.model.common.Country',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'commonController/getCountryList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		//for State combo list
		stateList:{
			 model:'CapsPay.model.common.State',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'commonController/getStateList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		//for contract name combo list
		contractList:{
			model:'CapsPay.model.setup.Contracts',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getContractsList',
		            extraParams:{
		            	filterByParam:'deleted',
		            	orderByParam1:'contractName',
		            	orderByParam2:'contractType'
		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		//for contract type combo list
		contractTypeList:{
			model:'CapsPay.model.ComboModel',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'CONTRACT-TYPE'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		//for location combo list
		locationCodeList:{
			model:'CapsPay.model.system.Location',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getLocationList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		//for office combo list
		officeList:{
			model:'CapsPay.model.setup.Office',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getOfficeList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		//for Work Status List By Distinct Status
		WorkStatusListByDistinctStatus:{
			model:'CapsPay.model.system.WorkStatus',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'commonController/getWorkStatusListByDistinctStatus',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		
		eorList:{
			model:'CapsPay.model.eor.Eor',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'eorController/getEorComboList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		
	}
    //TODO - add data, formulas and/or methods to support your view
});