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
    public partial class frmResults : Form
    {
        int m_WidthOffset, m_HeightOffset;
        private DataTable m_DTResults;

        public DataTable dtResults
        {
            get
            {
                return m_DTResults;
            }
            set
            {
                m_DTResults = value;
                dgvResults.DataSource = m_DTResults;
                dgvResults.Refresh();
                this.Text = m_DTResults.TableName;
            }
        }


        public frmResults()
        {
            InitializeComponent();
        }

        private void frmResults_Load(object sender, EventArgs e)
        {
            m_HeightOffset = this.Height - dgvResults.Height;
            m_WidthOffset = this.Width - dgvResults.Width;

        }

        private void frmResults_Resize(object sender, EventArgs e)
        {
            dgvResults.Height = this.Height - m_HeightOffset;
            dgvResults.Width = this.Width - m_WidthOffset;
        }
    }
}
