class Queries {
  static const String getMenuCategories = r'''
    query {
      menuCategories {
        id
        name
        slug
      }
    }
  ''';

  static const String getMenuItems = r'''
    query MenuItems($categoryId: ID, $search: String) {
      menuItems(categoryId: $categoryId, search: $search) {
        id
        name
        slug
        description
        price
        category { id, name, slug }
        isAvailable
        prepTime
        rating
        isPopular
        dietaryTags { id, name, icon }
        customizations { id, name, additionalPrice }
      }
    }
  ''';

  static const String getAvailableTables = r'''
    query {
      availableTables {
        id
        number
      }
    }
  ''';

  static const String getCurrentOrder = r'''
    query {
      currentOrder {
        id
        status
        createdAt
        estimatedDelivery
        items {
          id
          menuItem { id, name, price }
          quantity
          specialInstructions
          customizations { id, name, additionalPrice }
        }
        total
      }
    }
  ''';

  static const String getPastOrders = r'''
    query {
      pastOrders {
        id
        status
        createdAt
        items { id, menuItem { name }, quantity }
        total
      }
    }
  ''';

  static const String getFavorites = r'''
    query {
      favorites {
        id
        menuItem { id, name, description, price, prepTime, rating, category { id }, dietaryTags { id, name, icon } }
      }
    }
  ''';

  static const String getNotifications = r'''
    query {
      notifications {
        id
        message
        isRead
        order { id }
      }
    }
  ''';

  static const String getWaiterDashboardData = r'''
    query WaiterDashboardData($waiterId: ID!) {
      waiterDashboardData(waiterId: $waiterId) {
        tables {
          id
          number
          capacity
          status
        }
        orders {
          id
          tableNumber
          status
          total
          createdAt
          items {
            id
            menuItem {
              name
            }
            quantity
            price
            status
            specialInstructions
          }
        }
        notifications {
          id
          message
          isRead
          createdAt
        }
      }
    }
  ''';

  static const String getChefDashboard = r'''
    query ChefDashboard {
      chefDashboard {
        activeTickets {
          id
          createdAt
          orderItem {
            menuItem {
              name
            }
          }
        }
        lowInventory {
          id
          name
          quantityInStock
          unit
        }
        orderStats {
          pendingCount
          preparingCount
          readyCount
        }
      }
    }
  ''';

  static const String getAdminDashboardStats = r'''
    query GetAdminDashboardStats {
      adminDashboardStats {
        totalOrders
        activeOrders
        revenueToday
        revenueWeek
        revenueMonth
        newCustomers
        staffOnDuty
        availableTables
        occupiedTables
        lowStockItems {
          id
          name
          unit
          quantityInStock
          reorderLevel
        }
        popularItems {
          id
          name
          price
          category {
            name
          }
        }
        orderStats {
          total
          pending
          preparing
          ready
          served
        }
      }
    }
  ''';

  static const String getUserReservations = r'''
    query UserReservations {
      userReservations {
        id
        date
        time
        guests
        name
        email
        phone
        specialRequests
        status
        cancellationFee
        table {
          number
        }
      }
    }
  ''';

  static const String getInventoryItems = r'''
    query GetInventoryItems {
      inventoryItems {
        id
        name
        unit
        quantityInStock
        reorderLevel
      }
    }
  ''';
}
