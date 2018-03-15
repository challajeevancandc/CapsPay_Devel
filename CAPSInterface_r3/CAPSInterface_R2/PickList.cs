using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
// using System.Linq;
using System.Text;
using System.Windows.Forms;

namespace CAPSCSVInterface
{
    public partial class PickList : Form
    {
        private DataTable m_Items;

        public DataTable PickListItems
        {
            get 
            {
                DataTable dtOutput = new DataTable();
                dtOutput = m_Items.Copy();
                return dtOutput; 
            }
            set 
            { 
                m_Items = value;
                dgvPickList.DataSource = m_Items;
            }

        }
        public PickList()
        {
            InitializeComponent();
        }

        private void PickList_Load(object sender, EventArgs e)
        {

        }
    }
}
