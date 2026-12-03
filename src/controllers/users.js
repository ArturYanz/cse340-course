import bcrypt from 'bcrypt';
import {
    createUser,
    authenticateUser,
    getAllUsers
} from '../models/users.js';
import { getProjectsByVolunteer } from '../models/projects.js';



const requireLogin = (req, res, next) => {
    if (!req.session || !req.session.user) {
        req.flash('error', 'You must be logged in to access that page.');
        return res.redirect('/login');
    }
    next();
};

const requireRole = (role) => {
    return (req, res, next) => {

        if (!req.session || !req.session.user) {
            req.flash('error', 'You must be logged in to access this page.');
            return res.redirect('/login');
        }

        if (req.session.user.role_name !== role) {
            req.flash('error', 'You do not have permission to access this page.');
            return res.redirect('/dashboard');
        }

        next();
    };
};

const showUserRegistrationForm = async (req, res) => {
    const errors = req.flash('error');

    res.render('register', {
        title: 'Register',
        error: errors[0]
    });
};

const processUserRegistrationForm = async (req, res) => {
    const { name, email, password } = req.body;

    try {
        const saltRounds = 10;
        const passwordHash = await bcrypt.hash(password, saltRounds);

        await createUser(name, email, passwordHash);

        req.flash('success', 'Your account has been created successfully!');
        return res.redirect('/');

    } catch (error) {
        console.error('Error creating user:', error);

        if (error.code === '23505') {
            req.flash('error', 'This email is already registered.');
            return res.redirect('/register');
        }

        req.flash('error', 'An error occurred while creating your account.');
        return res.redirect('/register');
    }
};

const showLoginForm = (req, res) => {
    const errors = req.flash('error');

    res.render('login', {
        title: 'Login',
        error: errors[0]
    });
};

const processLoginForm = async (req, res) => {
    const { email, password } = req.body;

    try {
        const user = await authenticateUser(email, password);

        if (user) {
            req.session.user = user;

            req.flash('success', 'Login Succesful');

            if (res.locals.NODE_ENV === 'development') {
                console.log('User logged in:', user);
            }
            return res.redirect('/dashboard');
        } else {
            req.flash('error', 'Invalid email or password.');
            return res.redirect('/login');
        }
    } catch (error) {
        console.error('Error during login:', error);

        req.flash('error', 'An error occurred during login. Please try again.');
        return res.redirect('/login');
    }
};

const processLogout = (req, res) => {
    req.session.destroy((error) => {
        if (error) {
            console.error('Error destroying session:', error);
            return res.redirect('/');
        }

        res.redirect('/login');
    });
};


const showDashboard = async (req, res) => {
    const user = req.session.user;

    const volunteerProjects = await getProjectsByVolunteer(user.user_id);

    res.render('dashboard', {
        title: 'Dashboard',
        name: user.name,
        email: user.email,
        role: user.role_name,
        volunteerProjects
    });
};


const showUsersPage = async (req, res) => {
    try {
        const users = await getAllUsers();

        res.render('users', {
            title: 'Registered Users',
            users
        });
    
    } catch (error) {
        console.error('Error retrieving users:', error);

        req.flash('error', 'An error occurred while retrieving users.');
        return res.redirect('/dashboard');
    }
    
};

export {
    showUserRegistrationForm,
    processUserRegistrationForm,
    showLoginForm,
    processLoginForm,
    processLogout,
    requireLogin,
    showDashboard,
    requireRole,
    showUsersPage
};
