const express = require('express');
const router = express.Router();
const { pool } = require('../app');

// Get all donations
router.get('/', async (req, res) => {
  try {
    const [donations] = await pool.query(`
      SELECT d.*, b.title as book_title, dn.nickname as donor_name
      FROM Donation d
      JOIN Book b ON d.book_id = b.book_id
      JOIN Donor dn ON d.donor_phone = dn.donor_phone
      ORDER BY d.donation_time DESC
    `);
    
    res.render('donations/index', { 
      title: 'Benebook - Donations',
      donations: donations 
    });
  } catch (error) {
    console.error('Failed to fetch donations:', error);
    res.status(500).send('Server error: ' + error.message);
  }
});

// Display add donation form
router.get('/new', async (req, res) => {
  try {
    const [books] = await pool.query('SELECT * FROM Book');
    const [donors] = await pool.query('SELECT * FROM Donor');
    
    let selectedDonor = null;
    if (req.query.donor) {
      const [donorResult] = await pool.query('SELECT * FROM Donor WHERE donor_phone = ?', [req.query.donor]);
      if (donorResult.length > 0) {
        selectedDonor = donorResult[0];
      }
    }
    
    res.render('donations/new', { 
      title: 'Add New Donation',
      books,
      donors,
      selectedDonor
    });
  } catch (error) {
    console.error('Failed to fetch data for donation form:', error);
    res.status(500).send('Server error: ' + error.message);
  }
});

// Process add donation form
router.post('/', async (req, res) => {
  const connection = await pool.getConnection();
  
  try {
    await connection.beginTransaction();
    
    const { donor_phone, book_id, donation_quantity } = req.body;
    
    // Insert donation record
    const [result] = await connection.query(
      'INSERT INTO Donation (donor_phone, book_id, donation_quantity) VALUES (?, ?, ?)',
      [donor_phone, book_id, donation_quantity]
    );
    
    const donationId = result.insertId;
    
    // Generate thank you letter
    await connection.query('CALL GenerateThankYouLetter(?)', [donationId]);
    
    await connection.commit();
    
    res.redirect('/donations');
  } catch (error) {
    await connection.rollback();
    console.error('Failed to add donation:', error);
    res.status(500).send('Server error: ' + error.message);
  } finally {
    connection.release();
  }
});

// Get donation details
router.get('/:id', async (req, res) => {
    try {
      const [donations] = await pool.query(`
        SELECT d.*, b.title as book_title, dn.nickname as donor_name, dn.donor_phone
        FROM Donation d
        JOIN Book b ON d.book_id = b.book_id
        JOIN Donor dn ON d.donor_phone = dn.donor_phone
        WHERE d.donation_id = ?
      `, [req.params.id]);
      
      if (donations.length === 0) {
        return res.status(404).send('Donation record not found');
      }
      
      // Get thank you letter
      const [letters] = await pool.query(`
        SELECT * FROM ThankYouLetter WHERE donation_id = ?
      `, [req.params.id]);
      
      // Ensure letter properties are numeric
      let letter = null;
      if (letters.length > 0) {
        letter = {
          ...letters[0],
          // Ensure these properties are numeric
          extended_lifecycle: letters[0].extended_lifecycle !== null ? Number(letters[0].extended_lifecycle) : null,
          saved_co2: letters[0].saved_co2 !== null ? Number(letters[0].saved_co2) : null,
          saved_trees: letters[0].saved_trees !== null ? Number(letters[0].saved_trees) : null,
          public_fund: letters[0].public_fund !== null ? Number(letters[0].public_fund) : null
        };
      }
      
      res.render('donations/show', { 
        title: 'Donation Details',
        donation: donations[0],
        letter
      });
    } catch (error) {
      console.error('Failed to fetch donation details:', error);
      res.status(500).send('Server error: ' + error.message);
    }
  });

// Generate and display thank you letter
router.get('/:id/thankyou', async (req, res) => {
    try {
      // Get donation information
      const [donations] = await pool.query(`
        SELECT d.*, b.title as book_title, dn.nickname as donor_name
        FROM Donation d
        JOIN Book b ON d.book_id = b.book_id
        JOIN Donor dn ON d.donor_phone = dn.donor_phone
        WHERE d.donation_id = ?
      `, [req.params.id]);
      
      if (donations.length === 0) {
        return res.status(404).send('Donation record not found');
      }
      
      // Get thank you letter data
      const [letters] = await pool.query(`
        SELECT * FROM ThankYouLetter WHERE donation_id = ?
      `, [req.params.id]);
      
      if (letters.length === 0) {
        return res.status(404).send('No thank you letter found');
      }
      
      const donation = donations[0];
      const letter = letters[0];
      
      // Format data, ensure numeric types
      const impact = {
        extendedLifecycle: Number(letter.extended_lifecycle || 0).toFixed(1),
        savedCO2: Number(letter.saved_co2 || 0).toFixed(1),
        savedTrees: Number(letter.saved_trees || 0).toFixed(1),
        publicFund: Number(letter.public_fund || 0).toFixed(2)
      };
      
      // Generate thank you letter content
      const letterContent = generateThankYouContent(donation, impact);
      
      res.render('donations/thankyou', {
        title: 'Thank You Letter',
        donation,
        impact,
        letterContent,
        currentDate: new Date().toLocaleDateString('en-US', { year: 'numeric', month: 'long', day: 'numeric' })
      });
    } catch (error) {
      console.error('Failed to generate thank you letter:', error);
      res.status(500).send('Server error: ' + error.message);
    }
  });
  
  // Thank you letter content generation function
  function generateThankYouContent(donation, impact) {
    // Random selection of thank you phrases and environmental impact descriptions
    const thanksTemplates = [
      `Dear ${donation.donor_name},`,
      `Dear ${donation.donor_name},`,
      `Dear ${donation.donor_name},`
    ];
    
    const introTemplates = [
      `Thank you for donating ${donation.donation_quantity} ${donation.donation_quantity > 1 ? 'copies' : 'copy'} of "${donation.book_title}" to Benebook. Your generosity will bring knowledge and joy to more readers.`,
      `We greatly appreciate your support to Benebook. The ${donation.donation_quantity} ${donation.donation_quantity > 1 ? 'copies' : 'copy'} of "${donation.book_title}" you donated will continue to spread the power of reading.`,
      `We sincerely thank you for your donation of ${donation.donation_quantity} ${donation.donation_quantity > 1 ? 'copies' : 'copy'} of "${donation.book_title}", which has injected new vitality into our book recycling program.`
    ];
    
    const impactTemplates = [
      `Your donation will help extend book lifecycles by ${impact.extendedLifecycle} years, reduce carbon emissions by ${impact.savedCO2} kg, equivalent to protecting ${impact.savedTrees} trees, while contributing $${impact.publicFund} to our public fund.`,
      `Through this donation, you have successfully extended the lifecycle of books by ${impact.extendedLifecycle} years, reduced ${impact.savedCO2} kg of carbon emissions, protected about ${impact.savedTrees} trees, and donated $${impact.publicFund} to charitable causes.`,
      `The environmental value of your book donation is remarkable: extending book life by ${impact.extendedLifecycle} years, saving ${impact.savedCO2} kg of carbon emissions, protecting ${impact.savedTrees} precious trees, while adding $${impact.publicFund} to the public fund.`
    ];
    
    const closingTemplates = [
      `Each of your donations makes an important contribution to environmental protection and knowledge sharing. Thank you for joining Benebook in keeping books circulating and knowledge perpetuating.`,
      `Every book carries wisdom, and every donation conveys warmth. Thank you for partnering with Benebook and together protecting our green home and knowledge treasury.`,
      `Your generosity not only spreads knowledge but also lessens the burden on our planet. Benebook thanks you for your support and looks forward to continuing to work with you to create a better future.`
    ];
    
    const signatureTemplates = [
      `Sincerely,\nBenebook Team`,
      `With gratitude,\nBenebook Team`,
      `Best regards,\nBenebook Team`
    ];
    
    // Randomly select templates
    const getRandomItem = arr => arr[Math.floor(Math.random() * arr.length)];
    
    // Assemble thank you letter content
    return `${getRandomItem(thanksTemplates)}\n\n${getRandomItem(introTemplates)}\n\n${getRandomItem(impactTemplates)}\n\n${getRandomItem(closingTemplates)}\n\n${getRandomItem(signatureTemplates)}`;
  }

module.exports = router;