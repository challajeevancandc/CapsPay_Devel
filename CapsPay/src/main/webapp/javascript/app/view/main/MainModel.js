/**
 * This class is the view model for the Main view of the application.
 */
Ext.define('CapsPay.view.main.MainModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.NavigationMenuList'],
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
		}
	}
    //TODO - add data, formulas and/or methods to support your view
});