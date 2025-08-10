function getLocation() {
    if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition(
            (position) => {
                let lat = position.coords.latitude;
                let lon = position.coords.longitude;
                console.log(`Localização Capturada! Latitude: ${lat}, Longitude: ${lon}`);

                alert(`Localização obtida!\nLatitude: ${lat}, Longitude: ${lon}`);

                document.getElementById("latitude").value = lat;
                document.getElementById("longitude").value = lon;
                document.getElementById("submitBtn").click(); // Envia o formulário automaticamente
            },
            (error) => {
                console.error(`Erro ao obter localização: ${error.message}`);
                alert(`Erro ao obter localização: ${error.message}`);
            }
        );
    } else {
        alert("Geolocalização não suportada pelo seu navegador.");
    }
}
