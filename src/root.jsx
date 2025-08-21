import { Provider } from "react-redux";
import middleware from "./store/middleware"; // Import your custom middleware
import rootReducer from "./store/reducers"; // Import your root reducer

// Configure the Redux store
const store = configureStore({
  reducer: rootReducer,
  middleware: (getDefaultMiddleware) => getDefaultMiddleware().concat(middleware),
});

const Root = ({ children }) => {
  return <Provider store={store}>{children}</Provider>;
};

export default Root;
