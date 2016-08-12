/**
 * This class is the view model for the Navigation view of the application.
 */
Ext.define('CapsPay.view.navigation.NavigationPanelModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 
			'CapsPay.model.ComboModel',
			'CapsPay.util.Helper',
			'CapsPay.model.NavigationMenuList' ],
	alias : 'viewmodel.navigation',
	stores : {
		navigationMenuList : {
			type : 'tree',
			model : 'CapsPay.model.NavigationMenuList',
			autoLoad : false,
			rootVisible : false,
			defaultRootProperty : 'children',
			root : {
				text : 'CapsPay'
			},
			 proxy: {
		         type: 'ajax',
		         url:CapsPay.util.Helper.getServicePath()+'CapsPayMenuList.json',
		         reader: {
		             type: 'json',
		             rootProperty: 'children'
		         }
		     },
			 listeners : {
				 load : 'onMenuRender'
			 }
		},
		
		getMenuList : {
			type : 'tree',
			model : 'CapsPay.model.NavigationMenuList',
			autoLoad : true,
			rootVisible : false,
			defaultRootProperty : 'children',
			root : {
				text : 'CapsPay'
			},
			 proxy: {
		         type: 'ajax',
		         url:CapsPay.util.Helper.getServicePath()+'CapsPayMenuList.json',
		         reader: {
		             type: 'json',
		             rootProperty: 'children'
		         }
		     },
			 listeners : {
				 load : 'onMenuRender'
			 }
		}

		/*,

		themesList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'ThemeList.json',
				reader : {
					type : 'json',
					rootProperty : 'Themes'
				}
			}
		}*/
	}
// TODO - add data, formulas and/or methods to support your view
});