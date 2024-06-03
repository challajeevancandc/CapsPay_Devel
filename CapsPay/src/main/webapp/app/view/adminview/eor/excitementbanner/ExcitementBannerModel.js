/**
 * This class is the view model for the Excitement Banner detail view of the application.
 *
 * @author KHUSAB
 *
 */
Ext.define('CapsPay.view.adminview.eor.excitementbanner.ExcitementBannerModel', {
    extend : 'Ext.app.ViewModel',
    requires : ['CapsPay.model.eor.ExcitementBanner','CapsPay.model.client.Clients'],
    alias : 'viewmodel.eor-excitementbanner-viewmodel',
    stores : {
        getExcitementBanner : {
            model : 'CapsPay.model.eor.ExcitementBanner',
            autoLoad : true,
            autoDestroy : true,
            proxy : {
                type : 'ajax',
                url : 'excitementBannerController/getExcitementBanner',
                reader : {
                    type : 'json',
                    rootProperty : ''
                }
            }
        },

        subscribedClientList : {
            model : 'CapsPay.model.client.Clients',
            autoLoad : false,
            autoDestroy : true,
            proxy : {
                type : 'ajax',
                url : 'excitementBannerController/getSubscribedClientList',
                reader : {
                    type : 'json',
                    rootProperty : ''
                }
            }
        }
    }
});